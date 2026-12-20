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

/// @brief アプリ全体の状態を管理する ViewModel
///
/// アプリ起動時の初期化処理、言語設定、通知設定、および通信状況の監視を担当する。
class MainViewModel extends ChangeNotifier {
  /// _factory: DI ファクトリ（アプリ全体の自動処理で利用する依存を集約）
  final DependencyFactory _factory;

  /// initialized: アプリの初期化処理が完了したかどうか
  bool initialized = false;

  /// loggedIn: ユーザーがログイン済みかどうか
  bool loggedIn = false;

  /// locale: 現在適用中のアプリロケール
  Locale? locale;

  /// messengerKey: 通信状態変化などのスナックバー表示用キー
  final messengerKey = GlobalKey<ScaffoldMessengerState>();

  /// _connSub: ネットワーク接続状態変化ストリームの購読オブジェクト
  StreamSubscription<List<ConnectivityResult>>? _connSub;

  /// @brief アプリ起動時に Firebase・広告・認証・ローカル設定の初期化処理を実行する
  /// @return 非同期処理の完了を表す Future
  Future<void> init() async {
    WidgetsFlutterBinding.ensureInitialized();
    try {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
      try {
        // WebView が利用可能なときのみ広告 SDK を初期化
        // WebView が無効な端末で PacProcessor 例外が出るのを防ぐ
        if (await WebViewChecker.isAvailable()) {
          await MobileAds.instance.initialize();
        } else {
          debugPrint('WebView not available, skip MobileAds initialization');
        }
      } catch (e, s) {
        // 予期せぬ理由で初期化に失敗してもアプリが落ちないようログのみ出力
        debugPrint('MobileAds initialize failed: $e\n$s');
      }
      final systemLocale = WidgetsBinding.instance.platformDispatcher.locale;
      await FirebaseAuth.instance.setLanguageCode(systemLocale.languageCode);
      FirebaseFirestore.instance.settings = const Settings(persistenceEnabled: true);
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        loggedIn = true;
        // 起動速度を優先し、通知設定と自動評価はスプラッシュ解除と並行してバックグラウンドで実行する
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

  /// @brief 週次の買い物リスト通知を初期設定しスケジュール登録する
  /// @return 非同期処理の完了を表す Future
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

  /// @brief アプリ全体の状態を管理する MainViewModel を生成する
  /// @param factory テスト時などに差し替え可能な DI ファクトリ
  MainViewModel({DependencyFactory? factory})
      : _factory = factory ?? DependencyFactory.instance;

  /// @brief 在庫と価格を評価し、買い物予報・買い物リストをまとめて更新する
  ///
  /// N+1 クエリを防ぐため、必要な (category, itemType) ペアを重複排除して並列取得する。
  /// @return 非同期処理の完了を表す Future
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

      // 重複する (category, itemType) をまとめて並列取得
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

  /// @brief 端末の SharedPreferences から保存済みロケールを読み込んで適用する
  /// @return 非同期処理の完了を表す Future
  Future<void> _loadLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString('locale');
    if (code != null) {
      FirebaseAuth.instance.setLanguageCode(code);
      locale = Locale(code);
    }
  }

  /// @brief ログイン完了時にログイン状態を更新し、通知設定と自動評価を開始する
  /// @return 非同期処理の完了を表す Future
  Future<void> onLoggedIn() async {
    loggedIn = true;
    notifyListeners();
    unawaited(_setupNotification());
    unawaited(_runAutoEvaluation());
  }

  /// @brief 設定画面などで言語変更時にアプリ全体のロケールを更新して永続化する
  /// @param value 新しく設定するロケール
  /// @return 非同期処理の完了を表す Future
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

  /// @brief 初回フレーム描画後にネットワーク接続状態の監視を開始し、変化時にスナックバーで通知する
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

  /// @brief ViewModel 破棄時にネットワーク接続監視ストリームの購読を解除する
  @override
  void dispose() {
    _connSub?.cancel();
    super.dispose();
  }
}
