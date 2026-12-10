import 'package:flutter/material.dart';

/// @brief カード右上に表示するメニューボタンウィジェット
///
/// 在庫カードや買い物予報カードなどで操作メニューを開くための共通アイコンボタン
class CardMenuButton extends StatelessWidget {
  /// onPressed: ボタンをタップしたときのコールバック処理
  final VoidCallback onPressed;

  /// @brief CardMenuButton のコンストラクタ
  /// @param key ウィジェットキー
  /// @param onPressed ボタン押下時に実行されるコールバック
  const CardMenuButton({super.key, required this.onPressed});

  /// @brief メニューアイコンボタンを構築する
  /// @param context ビルドコンテキスト
  /// @return 縦三点リーダアイコンを持つ IconButton ウィジェット
  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.more_vert),
      onPressed: onPressed,
    );
  }
}
