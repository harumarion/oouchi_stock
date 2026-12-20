import 'package:flutter/material.dart';

/// @brief スプラッシュ画面ウィジェット
///
/// 画面名: アプリ起動時初期化画面（SplashScreen）
/// アプリ起動時の初期化中に表示され、アプリアイコンとローディングインジケータを画面中央に配置する
class SplashScreen extends StatelessWidget {
  /// @brief SplashScreen のコンストラクタ
  /// @param key ウィジェットキー
  const SplashScreen({super.key});

  /// @brief スプラッシュ画面のレイアウトを構築する
  /// @param context ビルドコンテキスト
  /// @return アプリアイコンと進行インジケータを含む Scaffold ウィジェット
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // アプリアイコン画像を表示
            // アイコンは web/icons/Icon-512.png を利用
            Image.asset('web/icons/Icon-512.png', width: 128, height: 128),
            const SizedBox(height: 24),
            // 初期化中を示すインジケータ
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
