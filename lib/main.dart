import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:oouchi_stock/i18n/app_localizations.dart';
import 'package:oouchi_stock/domain/entities/category.dart';
import 'package:oouchi_stock/presentation/pages/login_page.dart';
import 'package:oouchi_stock/presentation/pages/root_navigation_page.dart';
import 'package:oouchi_stock/core/theme/theme.dart';
import 'package:oouchi_stock/presentation/viewmodels/main_viewmodel.dart';
import 'package:oouchi_stock/presentation/widgets/splash_screen.dart';

// アプリのエントリーポイント。初期化処理中はスプラッシュ画面を表示する。

/// @brief アプリのエントリーポイント（起動時に AppLoader を起動する）
void main() {
  runApp(const AppLoader());
}

/// @brief アプリ起動時の初期化とログイン状態に応じた画面切り替えを行うウィジェット
///
/// Firebase や通知の初期設定を行い、完了次第 LoginPage または MyApp を表示する
class AppLoader extends StatefulWidget {
  /// @brief AppLoader を生成するコンストラクタ
  /// @param key ウィジェットキー
  const AppLoader({super.key});

  /// @brief AppLoader 用の State を生成する
  /// @return 生成した _AppLoaderState インスタンス
  @override
  State<AppLoader> createState() => _AppLoaderState();
}

/// @brief AppLoader の状態管理クラス
///
/// MainViewModel を監視し、初期化完了およびログイン状態に応じて表示画面を切り替える
class _AppLoaderState extends State<AppLoader> {
  /// _viewModel: 画面全体の状態を保持する ViewModel
  late final MainViewModel _viewModel;

  /// @brief ウィジェット初期化時に ViewModel の生成・リスナー登録・初期化処理を実行する
  @override
  void initState() {
    super.initState();
    _viewModel = MainViewModel()
      ..addListener(() {
        if (mounted) setState(() {});
      })
      ..init();
  }

  /// @brief ウィジェット破棄時に ViewModel のリソースを解放する
  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  /// @brief 初期化状態とログイン状態に応じた画面ウィジェットを構築する
  /// @param context ビルドコンテキスト
  /// @return スプラッシュ画面、ログイン画面、またはルート画面ウィジェット
  @override
  Widget build(BuildContext context) {
    if (!_viewModel.initialized) {
      // 初期化中はスプラッシュ画面を表示
      return const MaterialApp(
        home: SplashScreen(),
      );
    }
    if (!_viewModel.loggedIn) {
      // 未ログインならログイン画面を表示
      return MaterialApp(
        // アプリ名などのローカライズに必要なデリゲートを設定
        onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        // 共通のテーマ設定を適用
        theme: AppTheme.lightTheme,
        home: LoginPage(onLoggedIn: () async {
          await _viewModel.onLoggedIn();
        }),
      );
    }
    return MyApp(viewModel: _viewModel);
  }
}

/// @brief ログイン完了後に表示するアプリのルートウィジェット
///
/// ローカライズ設定・共通テーマを適用し、RootNavigationPage をホーム画面として表示する
class MyApp extends StatefulWidget {
  /// initialCategories: 起動時に渡される初期カテゴリ一覧（任意）
  final List<Category>? initialCategories;

  /// viewModel: アプリ全体の状態を管理する MainViewModel
  final MainViewModel viewModel;

  /// @brief MyApp を生成するコンストラクタ
  /// @param key ウィジェットキー
  /// @param initialCategories 初期カテゴリ一覧（任意）
  /// @param viewModel アプリ全体の状態を管理する ViewModel
  const MyApp({super.key, this.initialCategories, required this.viewModel});

  /// @brief MyApp 用の State を生成する
  /// @return 生成した MyAppState インスタンス
  @override
  State<MyApp> createState() => MyAppState();
}

/// @brief MyApp の状態管理クラス
///
/// ロケール変更処理、接続監視の開始、および MaterialApp の構築を担う
class MyAppState extends State<MyApp> {
  /// _viewModel: アプリ全体の状態を管理する MainViewModel
  late final MainViewModel _viewModel;

  /// _listener: ViewModel の状態変更時に画面を再描画するためのコールバック
  late final VoidCallback _listener;

  /// @brief ウィジェット初期化時に ViewModel の監視登録とネットワーク接続監視を開始する
  @override
  void initState() {
    super.initState();
    _viewModel = widget.viewModel;
    _listener = () {
      if (mounted) setState(() {});
    };
    _viewModel.addListener(_listener);
    _viewModel.startConnectivityWatch();
  }

  /// @brief アプリの表示ロケールを更新する（設定画面での言語変更時などに使用）
  /// @param locale 新しく適用するロケール
  /// @return 更新処理完了を表す Future
  Future<void> updateLocale(Locale locale) async {
    await _viewModel.updateLocale(locale);
  }

  /// @brief ウィジェット破棄時に ViewModel のリスナーを解除する
  @override
  void dispose() {
    _viewModel.removeListener(_listener);
    super.dispose();
  }

  /// @brief MaterialApp を構築し、RootNavigationPage を表示する
  /// @param context ビルドコンテキスト
  /// @return 構築された MaterialApp ウィジェット
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      scaffoldMessengerKey: _viewModel.messengerKey,
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      locale: _viewModel.locale,
      // 共通のテーマ設定を適用
      theme: AppTheme.lightTheme,
      // 画面下部のメニューで各機能へ移動できる RootNavigationPage を表示
      home: const RootNavigationPage(),
    );
  }
}

