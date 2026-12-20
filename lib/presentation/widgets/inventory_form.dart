import 'package:flutter/material.dart';
import 'package:oouchi_stock/i18n/app_localizations.dart';
import 'package:oouchi_stock/domain/entities/category.dart';
import 'package:oouchi_stock/presentation/viewmodels/inventory_form_viewmodel.dart';
import 'package:oouchi_stock/core/utils/unit_localization.dart';
import 'package:oouchi_stock/core/utils/item_type_localization.dart';
import 'package:oouchi_stock/core/utils/input_validators.dart';

/// @brief 商品登録・編集共通の入力フォームウィジェット
///
/// 画面名: 在庫追加画面（AddInventoryPage）・在庫編集画面（EditInventoryPage）
/// 商品名・カテゴリ・品種・数量・容量・単位・メモの入力および保存ボタン押下イベントを提供する
class InventoryForm extends StatelessWidget {
  /// viewModel: 在庫フォームの入力状態とバリデーションを管理する ViewModel
  final InventoryFormViewModel viewModel;

  /// includeQuantity: 個数増減コントロールと総容量表示を含めるかどうか
  final bool includeQuantity;

  /// onSave: 保存ボタン押下時のコールバック
  final VoidCallback onSave;

  /// quantity: 現在の在庫個数
  final double quantity;

  /// onQuantityChanged: 個数増減ボタン押下時のコールバック（増減値を受け取る）
  final void Function(double delta)? onQuantityChanged;

  /// @brief InventoryForm のコンストラクタ
  /// @param key ウィジェットキー
  /// @param viewModel フォーム状態管理用 ViewModel
  /// @param onSave 保存ボタン押下時のコールバック
  /// @param includeQuantity 個数入力欄を表示する場合 true
  /// @param quantity 初期または現在の個数
  /// @param onQuantityChanged 個数変更時のコールバック
  const InventoryForm({
    super.key,
    required this.viewModel,
    required this.onSave,
    this.includeQuantity = false,
    this.quantity = 0,
    this.onQuantityChanged,
  });

  /// @brief 商品登録・編集フォームウィジェットを構築する
  /// @param context ビルドコンテキスト
  /// @return 入力項目と保存ボタンを含む Form ウィジェット
  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Form(
      key: viewModel.formKey,
      child: ListView(
        children: [
          TextFormField(
            initialValue: viewModel.itemName,
            decoration: InputDecoration(labelText: loc.itemName),
            onChanged: viewModel.setItemName,
            validator: (v) =>
                v == null || v.isEmpty ? loc.itemNameRequired : null,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<Category>(
            decoration: InputDecoration(labelText: loc.category),
            value: viewModel.category,
            items: viewModel.categories
                .map((c) => DropdownMenuItem(value: c, child: Text(c.name)))
                .toList(),
            onChanged: (v) {
              if (v != null) viewModel.changeCategory(v);
            },
          ),
          const SizedBox(height: 12),
          Builder(builder: (context) {
            final itemTypes =
                viewModel.typesMap[viewModel.category?.name] ?? [viewModel.itemType];
            if (!itemTypes.contains(viewModel.itemType)) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                viewModel.changeItemType(itemTypes.first);
              });
            }
            return DropdownButtonFormField<String>(
              decoration: InputDecoration(labelText: loc.itemType),
              value: itemTypes.contains(viewModel.itemType)
                  ? viewModel.itemType
                  : null,
              items: itemTypes
                  .map((t) => DropdownMenuItem(
                        value: t,
                        child: Text(localizeItemType(context, t)),
                      ))
                  .toList(),
              onChanged: (v) {
                if (v != null) viewModel.changeItemType(v);
              },
            );
          }),
          const SizedBox(height: 12),
          if (includeQuantity)
            Row(
              children: [
                Text('${loc.pieceCount}:'),
                IconButton(
                  icon: const Icon(Icons.remove),
                  onPressed: () => onQuantityChanged?.call(-1),
                ),
                Text(quantity.toStringAsFixed(0)),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () => onQuantityChanged?.call(1),
                ),
              ],
            ),
          if (includeQuantity) const SizedBox(height: 12),
          // 容量入力欄。数値キーボードが表示される
          TextFormField(
            decoration: InputDecoration(labelText: loc.volume),
            initialValue: viewModel.volume.toString(),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: viewModel.setVolume,
            validator: (v) => positiveNumberValidator(context, v),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            decoration: InputDecoration(labelText: loc.unit),
            value: viewModel.unit,
            items: viewModel.units
                .map((u) => DropdownMenuItem(
                      value: u,
                      child: Text(localizeUnit(context, u)),
                    ))
                .toList(),
            onChanged: (v) {
              if (v != null) viewModel.setUnit(v);
            },
          ),
          const SizedBox(height: 12),
          if (includeQuantity)
            Text(
              loc.totalVolume(
                localizeUnit(context, viewModel.unit),
                (quantity * viewModel.volume).toStringAsFixed(2),
              ),
              style: const TextStyle(fontSize: 20),
            ),
          if (includeQuantity) const SizedBox(height: 12),
          TextFormField(
            initialValue: viewModel.note,
            decoration: InputDecoration(labelText: loc.memoOptional),
            onChanged: viewModel.setNote,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            icon: const Icon(Icons.save),
            label: Text(loc.save),
            onPressed: onSave,
          ),
        ],
      ),
    );
  }
}
