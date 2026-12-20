import 'package:flutter/material.dart';

/// @brief 複数画面で共通利用するカードのベースウィジェット
///
/// 画面名: 買い物リスト・買い物予報・セール情報などの各種カード共通
/// カードの余白を統一し、必要に応じて右スワイプ削除（Dismissible）機能を提供する
class ItemCard extends StatelessWidget {
  /// child: カード内部に表示する子ウィジェット
  final Widget child;

  /// dismissDirection: スワイプ削除を許可する方向（null の場合はスワイプ不可）
  final DismissDirection? dismissDirection;

  /// confirmDismiss: スワイプ削除確定前に確認を行うコールバック
  final Future<bool> Function(DismissDirection)? confirmDismiss;

  /// onDismissed: スワイプ削除完了時のコールバック
  final void Function(DismissDirection)? onDismissed;

  /// @brief ItemCard のコンストラクタ
  /// @param key ウィジェットキー
  /// @param child カード内コンテンツ
  /// @param dismissDirection スワイプ削除方向（任意）
  /// @param confirmDismiss 削除前確認コールバック（任意）
  /// @param onDismissed 削除完了時コールバック（任意）
  const ItemCard({
    super.key,
    required this.child,
    this.dismissDirection,
    this.confirmDismiss,
    this.onDismissed,
  });

  /// @brief 共通カードウィジェットを構築する
  /// @param context ビルドコンテキスト
  /// @return Card または Dismissible でラップされた Card ウィジェット
  @override
  Widget build(BuildContext context) {
    // どの画面でもカード幅を統一するため左右の余白は親ウィジェットで管理
    // カード間の縦方向の間隔のみここで定義する
    final card = Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: child,
    );
    if (dismissDirection != null) {
      return Dismissible(
        key: key ?? UniqueKey(),
        direction: dismissDirection!,
        confirmDismiss: confirmDismiss,
        onDismissed: onDismissed,
        background: Container(
          color: Colors.red,
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.only(left: 16),
          child: const Icon(Icons.delete, color: Colors.white),
        ),
        child: card,
      );
    }
    return card;
  }
}
