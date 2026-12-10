import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

// google_mobile_ads 4.0.0 以上で動作する広告表示用ウィジェット
import 'package:oouchi_stock/domain/usecases/load_ad_enabled.dart';
import 'package:oouchi_stock/core/di/dependency_factory.dart';

/// @brief 画面下部に表示するバナー広告ウィジェット
///
/// google_mobile_ads 4.0.0 以上で動作し、各画面の下部共通エリアで広告表示を担当する
class AdBanner extends StatefulWidget {
  /// @brief AdBanner のコンストラクタ
  /// @param key ウィジェットキー
  const AdBanner({super.key});

  /// @brief 広告ウィジェットの状態管理クラスを生成する
  /// @return 生成された _AdBannerState インスタンス
  @override
  State<AdBanner> createState() => _AdBannerState();
}

/// @brief AdBanner の状態管理クラス
///
/// バナー広告表示設定の読み込み、広告オブジェクトの初期化・破棄および描画制御を行う
class _AdBannerState extends State<AdBanner> {
  /// _ad: 読み込んだバナー広告オブジェクト
  BannerAd? _ad;

  /// _enabled: 広告表示が有効かどうかのフラグ
  bool _enabled = true;

  /// _loadUsecase: 広告設定を読み込むユースケース
  final LoadAdEnabled _loadUsecase =
      DependencyFactory.instance.createLoadAdEnabled();

  /// @brief ウィジェット初期化時に広告の読み込みを開始する
  @override
  void initState() {
    super.initState();
    // 画面表示時に広告の読み込みを開始する
    _initAd();
  }

  /// @brief 広告表示設定を確認し、有効かつモバイル環境であればバナー広告を読み込む
  /// @return 処理完了を表す Future
  Future<void> _initAd() async {
    // 広告表示設定を読み込み、無効な場合は処理を中断
    _enabled = await _loadUsecase();
    // Android と iOS 以外では広告を表示しない
    if (!_enabled || (!Platform.isAndroid && !Platform.isIOS)) {
      _enabled = false;
      return;
    }
    try {
      final banner = BannerAd(
        size: AdSize.banner,
        adUnitId: _adUnitId,
        listener: BannerAdListener(
          onAdLoaded: (_) => setState(() {}),
          onAdFailedToLoad: (ad, error) {
            ad.dispose();
          },
        ),
        request: const AdRequest(),
      );
      await banner.load();
      if (mounted) setState(() => _ad = banner);
    } catch (e, s) {
      // 非対応プラットフォームなどで例外が発生した場合はログのみ出力
      debugPrint('AdBanner init failed: $e\n$s');
    }
  }

  /// @brief プラットフォームに応じた広告ユニットIDを取得する
  ///
  /// 実機ではそれぞれのプラットフォーム用テストIDを、
  /// それ以外の環境(テストやデスクトップ)では Android 用テストIDを返す
  /// @return 広告ユニットID文字列
  String get _adUnitId {
    if (Platform.isIOS) {
      // iOS 用テストID
      return 'ca-app-pub-3940256099942544/2934735716';
    }
    // Android またはその他のプラットフォーム
    return 'ca-app-pub-3940256099942544/6300978111';
  }

  /// @brief バナー広告領域のウィジェットを構築する
  /// @param context ビルドコンテキスト
  /// @return 広告表示ウィジェット（無効または未読込時は空ウィジェット）
  @override
  Widget build(BuildContext context) {
    // 設定が無効または広告が読み込めていない場合は空の領域だけ表示
    if (!_enabled || _ad == null) return const SizedBox.shrink();
    // 底部メニューと同じ高さに広告を表示する
    return SizedBox(
      width: double.infinity,
      height: kBottomNavigationBarHeight,
      child: Center(
        child: SizedBox(
          width: _ad!.size.width.toDouble(),
          height: _ad!.size.height.toDouble(),
          child: AdWidget(ad: _ad!),
        ),
      ),
    );
  }

  /// @brief ウィジェット破棄時に読み込んだ広告リソースを解放する
  @override
  void dispose() {
    // 読み込んだ広告を解放
    _ad?.dispose();
    super.dispose();
  }
}
