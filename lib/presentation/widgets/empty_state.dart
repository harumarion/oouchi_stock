import 'package:flutter/material.dart';

/// @brief データ未登録時の案内表示を行う共通ウィジェット
///
/// 画面名: 在庫一覧・買い物リスト・セール情報・履歴などの各種ページ共通
/// メッセージと任意のアクションボタンを中央に配置する
class EmptyState extends StatelessWidget {
  /// message: 空状態時に表示する案内メッセージ
  final String message;

  /// buttonLabel: 案内ボタンに表示するラベル（null の場合はボタン非表示）
  final String? buttonLabel;

  /// onPressed: 案内ボタン押下時のコールバック
  final VoidCallback? onPressed;

  /// @brief EmptyState のコンストラクタ
  /// @param key ウィジェットキー
  /// @param message 表示メッセージ
  /// @param buttonLabel アクションボタンのラベル（任意）
  /// @param onPressed アクションボタン押下時の処理（任意）
  const EmptyState({
    super.key,
    required this.message,
    this.buttonLabel,
    this.onPressed,
  });

  /// @brief 空状態案内ウィジェットを構築する
  /// @param context ビルドコンテキスト
  /// @return 中央揃えの案内テキストおよびボタンを含む Center ウィジェット
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message),
          if (buttonLabel != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: ElevatedButton(
                onPressed: onPressed,
                child: Text(buttonLabel!),
              ),
            ),
        ],
      ),
    );
  }
}
