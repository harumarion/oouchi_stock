import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:oouchi_stock/core/utils/webview_checker.dart';
import 'package:oouchi_stock/firebase_options.dart';
import 'package:oouchi_stock/core/services/notification_service.dart';
import 'package:oouchi_stock/i18n/app_localizations.dart';
import 'package:oouchi_stock/domain/entities/price_info.dart';
import 'package:oouchi_stock/core/di/dependency_factory.dart';
import 'package:oouchi_stock/domain/usecases/fetch_all_inventory.dart';
import 'package:oouchi_stock/domain/usecases/watch_price_by_type.dart';
import 'package:oouchi_stock/domain/usecases/auto_add_prediction_item.dart';
import 'package:oouchi_stock/domain/usecases/auto_add_buy_item.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// アプリ全体�E状態を管琁E��めEViewModel
/// 初期化や言語設定、E��信状況�E監視を拁E��すめE
class MainViewModel extends ChangeNotifier {
  /// DI ファクトリ�E�アプリ全体�E自動�E琁E��利用する依存を雁E��E��E
  final DependencyFactory _factory;

  /// 初期化完亁E��ラグ
  bool initialized = false;

  /// ログイン済みフラグ
  bool loggedIn = false;

  /// 現在のロケール
  Locale? locale;

  /// スナックバ�E表示用キー
  final messengerKey = GlobalKey<ScaffoldMessengerState>();

  StreamSubscription<List<ConnectivityResult>>? _connSub;

  /// 初期化�E琁E��実衁E
  Future<void> init() async {
    WidgetsFlutterBinding.ensureInitialized();
    try {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
      try {
        // WebView が利用可能なとき�Eみ庁E�� SDK を�E期化
        // WebView が無効な端末で PacProcessor 例外が出る�Eを防ぁE
        if (await WebViewChecker.isAvailable()) {
          await MobileAds.instance.initialize();
        } else {
          debugPrint('WebView not available, skip MobileAds initialization');
        }
      } catch (e, s) {
        // 予期せぬ琁E��で初期化に失敗してもアプリが落ちなぁE��ぁE��グのみ出劁E
        debugPrint('MobileAds initialize failed: $e\n$s');
      }
      final systemLocale = WidgetsBinding.instance.platformDispatcher.locale;
      await FirebaseAuth.instance.setLanguageCode(systemLocale.languageCode);
      FirebaseFirestore.instance.settings = const Settings(persistenceEnabled: true);
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        loggedIn = true;
        // 起動速度を優先し、E��知設定と自動評価はスプラチE��ュ解除と並行してバックグラウンドで実行すめE
        unawaited(_setupNotification());
        unawaited(_runAutoEvaluation());
      }
      await _loadLocale();
    } catch (e, s) {
      debugPrint('MainViewModel.init failed: $e\n$s');
    } finally {
      initialized = true;
      notifyListeners();
    }
  }

  /// 通知設定を行う
  Future<void> _setupNotification() async {
    try {
      final locale = WidgetsBinding.instance.platformDispatcher.locale;
      final loc = await AppLocalizations.delegate.load(locale);
      final notification = NotificationService();
      await notification.init();
      await notification.scheduleWeekly(
        id: 0,
        title: loc.buyListNotificationTitle,
        body: loc.buyListNotificationBody,
      );
    } catch (e, s) {
      debugPrint('MainViewModel._setupNotification failed: $e\n$s');
    }
  }

  MainViewModel({DependencyFactory? factory})
      : _factory = factory ?? DependencyFactory.instance;

  /// 在庫と価格を評価し、買ぁE��予報・買ぁE��リストをまとめて更新する
  /// N+1 クエリを防ぐため、忁E��な (category, itemType) ペアを重褁E��除して並列取得すめE
  Future<void> _runAutoEvaluation() async {
    try {
      final FetchAllInventory fetchAll = _factory.createFetchAllInventory();
      final WatchPriceByType watchPrice = _factory.createWatchPriceByType();
      final list = await fetchAll();
      if (list.isEmpty) return;

      final settings = await _factory.loadPurchaseDecisionSettings();
      final decision = _factory.createPurchaseDecision(
        threshold: 2,
        settings: settings,
      );
      final AutoAddPredictionItem autoPrediction =
          _factory.createAutoAddPredictionItem(decision);
      final AutoAddBuyItem autoBuyList =
          _factory.createAutoAddBuyItem(decision);

      // 重褁E��めE(category, itemType) をまとめて並列取征E
      final typeKeys = <String, ({String category, String itemType})>{};
      for (final inv in list) {
        final key = '${inv.category}\u0000${inv.itemType}';
        typeKeys.putIfAbsent(
          key,
          () => (category: inv.category, itemType: inv.itemType),
        );
      }

      final priceMap = <String, PriceInfo?>{};
      await Future.wait(typeKeys.entries.map((entry) async {
        try {
          final prices = await watchPrice(
            entry.value.category,
            entry.value.itemType,
          ).first;
          priceMap[entry.key] = prices.isNotEmpty ? prices.first : null;
        } catch (e, s) {
          debugPrint('watchPrice failed for ${entry.key}: $e\n$s');
          priceMap[entry.key] = null;
        }
      }));

      for (final inv in list) {
        final key = '${inv.category}\u0000${inv.itemType}';
        final price = priceMap[key];
        await autoPrediction(inv, price);
        await autoBuyList(inv, price);
      }
    } catch (e, s) {
      debugPrint('MainViewModel._runAutoEvaluation failed: $e\n$s');
    }
  }

  /// 端末設定から保存済みロケールを読み込む
  Future<void> _loadLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString('locale');
    if (code != null) {
      FirebaseAuth.instance.setLanguageCode(code);
      locale = Locale(code);
    }
  }

  /// ログイン完亁E���E処琁E��行う
  Future<void> onLoggedIn() async {
    loggedIn = true;
    notifyListeners();
    unawaited(_setupNotification());
    unawaited(_runAutoEvaluation());
  }

  /// アプリ全体�Eロケールを更新
  Future<void> updateLocale(Locale value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('locale', value.languageCode);
      await FirebaseAuth.instance.setLanguageCode(value.languageCode);
      locale = value;
      notifyListeners();
    } catch (e, s) {
      debugPrint('MainViewModel.updateLocale failed: $e\n$s');
    }
  }

  /// 接続状態�E監視を開姁E
  void startConnectivityWatch() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _connSub = Connectivity().onConnectivityChanged.listen((results) {
        final offline = results.every((r) => r == ConnectivityResult.none);
        final ctx = messengerKey.currentContext;
        if (ctx == null || !ctx.mounted) return;
        final loc = AppLocalizations.of(ctx);
        if (loc == null) return;
        final text = offline ? loc.offline : loc.online;
        messengerKey.currentState?.showSnackBar(
          SnackBar(content: Text(text)),
        );
      });
    });
  }

  @override
  void dispose() {
    _connSub?.cancel();
    super.dispose();
  }
}
