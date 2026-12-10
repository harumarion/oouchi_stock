import 'package:flutter/material.dart';
import 'package:oouchi_stock/domain/entities/inventory.dart';
import 'package:oouchi_stock/i18n/app_localizations.dart';
import 'package:oouchi_stock/core/utils/inventory_display.dart';

/// @brief ホーム画面のダッシュボードで使用する在庫状況タイルウィジェット
///
/// 画面名: ホーム画面（HomePage）
/// 残日数やセール状態に応じて枠線色を変更し、買い物リスト追加ボタンのタップイベントを提供する
class DashboardTile extends StatelessWidget {
  /// inventory: 表示対象の在庫エンティティ
  final Inventory inventory;

  /// daysLeft: 在庫が切れるまでの予測残り日数
  final int daysLeft;

  /// onSale: セール対象商品かどうかのフラグ
  final bool onSale;

  /// onAdd: 買い物リスト追加ボタン押下時のコールバック
  final VoidCallback onAdd;

  /// @brief DashboardTile のコンストラクタ
  /// @param key ウィジェットキー
  /// @param inventory 表示対象の在庫データ
  /// @param daysLeft 予測残り日数
  /// @param onSale セール対象フラグ
  /// @param onAdd 買い物リスト追加ボタン押下時のコールバック
  const DashboardTile({
    super.key,
    required this.inventory,
    required this.daysLeft,
    required this.onSale,
    required this.onAdd,
  });

  /// @brief ダッシュボード用タイルウィジェットを構築する
  /// @param context ビルドコンテキスト
  /// @return 枠線色分けと追加ボタンを含む Container ウィジェット
  @override
  Widget build(BuildContext context) {
    // 残日数に応じて枠線の色を変える
    Color borderColor = Colors.grey;
    if (inventory.quantity <= 0 || daysLeft <= 0) {
      borderColor = Colors.red;
    } else if (daysLeft <= 3) {
      borderColor = Colors.orange;
    } else if (onSale) {
      borderColor = Colors.blue;
    }

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: borderColor, width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            inventory.itemName,
            // タイルでもカードタイトル用スタイルを採用
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          // 残り日数をローカライズして表示
          Text(AppLocalizations.of(context)!.daysLeft(daysLeft.toString())),
          const SizedBox(height: 4),
          // 数量は単位を付けずに表示 -> 新関数でローカライズ
          // ダッシュボードタイルに在庫数量と総容量を表示
          Text(formatRemaining(context, inventory)),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: onAdd,
            child: Text(AppLocalizations.of(context)!.addToBuyList),
          ),
        ],
      ),
    );
  }
}
