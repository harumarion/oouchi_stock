import 'package:flutter/material.dart';

import 'package:oouchi_stock/domain/entities/inventory.dart';
import 'package:oouchi_stock/core/utils/item_type_localization.dart';

/// @brief 在庫を選択する共通ドロップダウンウィジェット
///
/// 画面名: セール情報追加画面・セール情報編集画面など
/// 在庫一覧を「商品名 / 品種」形式で選択肢に表示し、選択変更イベントを通知する
class InventoryDropdown extends StatelessWidget {
  /// label: ドロップダウンのラベルテキスト
  final String label;

  /// inventories: 選択肢として表示する在庫一覧
  final List<Inventory> inventories;

  /// value: 現在選択中の在庫エンティティ
  final Inventory? value;

  /// onChanged: 選択変更時のコールバック
  final ValueChanged<Inventory?> onChanged;

  /// @brief InventoryDropdown のコンストラクタ
  /// @param key ウィジェットキー
  /// @param label 入力フィールドのラベル
  /// @param inventories 選択肢の在庫リスト
  /// @param value 初期選択または現在の選択値
  /// @param onChanged 選択変更時のコールバック
  const InventoryDropdown({
    super.key,
    required this.label,
    required this.inventories,
    required this.value,
    required this.onChanged,
  });

  /// @brief 在庫選択用ドロップダウンフォームフィールドを構築する
  /// @param context ビルドコンテキスト
  /// @return DropdownButtonFormField<Inventory> ウィジェット
  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<Inventory>(
      decoration: InputDecoration(labelText: label),
      value: value,
      items: inventories
          .map(
            (e) => DropdownMenuItem(
              value: e,
              // 商品名 / 品種 の順で表示する
              child: Text('${e.itemName} / ${localizeItemType(context, e.itemType)}'),
            ),
          )
          .toList(),
      onChanged: onChanged,
    );
  }
}
