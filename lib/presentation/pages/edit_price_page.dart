import 'package:flutter/material.dart';
import 'package:oouchi_stock/i18n/app_localizations.dart';

import 'package:oouchi_stock/domain/entities/price_info.dart';
import 'package:oouchi_stock/presentation/viewmodels/edit_price_viewmodel.dart';
import 'package:oouchi_stock/core/utils/input_validators.dart';
import 'package:oouchi_stock/core/utils/unit_localization.dart';
import 'package:oouchi_stock/presentation/pages/add_inventory_page.dart';
import 'package:oouchi_stock/presentation/widgets/inventory_dropdown.dart';

/// @brief セール情報編集画面（EditPricePage）
///
/// 画面名: セール情報編集画面
/// 登録済みの価格情報（商品・期限・数量・容量・価格・店舗・URL・メモ）を編集し保存ボタン押下で更新する
class EditPricePage extends StatefulWidget {
  /// info: 編集対象の価格情報エンティティ
  final PriceInfo info;

  /// @brief EditPricePage のコンストラクタ
  /// @param key ウィジェットキー
  /// @param info 編集対象の価格情報
  const EditPricePage({super.key, required this.info});

  /// @brief セール情報編集画面の状態管理クラスを生成する
  /// @return 生成された _EditPricePageState インスタンス
  @override
  State<EditPricePage> createState() => _EditPricePageState();
}

/// @brief EditPricePage の状態管理クラス
///
/// 価格情報編集フォームの状態監視、日付選択・単価計算および保存処理を制御する
class _EditPricePageState extends State<EditPricePage> {
  /// _viewModel: 画面状態を管理する ViewModel
  late final EditPriceViewModel _viewModel;

  /// @brief 画面初期化時に編集用 ViewModel を生成しリスナーを登録する
  @override
  void initState() {
    super.initState();
    _viewModel = EditPriceViewModel(widget.info)
      ..addListener(() {
        if (mounted) setState(() {});
      });
  }

  /// @brief 画面破棄時に ViewModel のリソースを解放する
  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  /// @brief セール情報編集画面のウィジェットツリーを構築する
  /// @param context ビルドコンテキスト
  /// @return 編集フォームと単価・保存ボタンを含む Scaffold ウィジェット
  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(loc.priceEditTitle)),
      body: !_viewModel.loaded
          ? const Center(child: CircularProgressIndicator())
          : _viewModel.inventories.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(loc.noItems),
                      const SizedBox(height: 8),
                      // 商品が未登録の場合に開く追加ボタン
                      ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const AddInventoryPage()),
                          );
                        },
                        child: Text(loc.addItem),
                      ),
                    ],
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _viewModel.formKey,
                    child: ListView(
                      children: [
                        // 商品名選択ドロップダウン
                        InventoryDropdown(
                          label: loc.itemName,
                          inventories: _viewModel.inventories,
                          value: _viewModel.inventory,
                          onChanged: (v) => setState(() => _viewModel.inventory = v),
                        ),
                        const SizedBox(height: 12),
                        ListTile(
                          title: Text(loc.expiry('${_viewModel.expiry.year}/${_viewModel.expiry.month}/${_viewModel.expiry.day}')),
                          trailing: const Icon(Icons.calendar_today),
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: context,
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                              initialDate: _viewModel.expiry,
                            );
                            if (picked != null) setState(() => _viewModel.expiry = picked);
                          },
                        ),
                        const SizedBox(height: 12),
                        // 数量入力欄。数値キーボードが表示される
                        TextFormField(
                          decoration: InputDecoration(labelText: loc.count),
                          initialValue: _viewModel.count.toString(),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          onChanged: (v) => setState(() => _viewModel.count = double.tryParse(v) ?? 1),
                          validator: (v) => positiveNumberValidator(context, v),
                        ),
                        const SizedBox(height: 12),
                        // 容量入力欄。数値キーボードが表示される
                        TextFormField(
                          decoration: InputDecoration(labelText: loc.volume),
                          initialValue: _viewModel.volume.toString(),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          onChanged: (v) => setState(() => _viewModel.volume = double.tryParse(v) ?? 1),
                          validator: (v) => positiveNumberValidator(context, v),
                        ),
                        const SizedBox(height: 12),
                        // 通常価格入力欄。数値キーボードが表示される
                        TextFormField(
                          decoration: InputDecoration(labelText: loc.regularPrice),
                          initialValue: _viewModel.regularPrice.toString(),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          onChanged: (v) => setState(() => _viewModel.regularPrice = double.tryParse(v) ?? 0),
                          validator: (v) => nonNegativeNumberValidator(context, v),
                        ),
                        const SizedBox(height: 12),
                        // セール価格入力欄。数値キーボードが表示される
                        TextFormField(
                          decoration: InputDecoration(labelText: loc.salePrice),
                          initialValue: _viewModel.salePrice.toString(),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          onChanged: (v) => setState(() => _viewModel.salePrice = double.tryParse(v) ?? 0),
                          validator: (v) => nonNegativeNumberValidator(context, v),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          decoration: InputDecoration(labelText: loc.shop),
                          initialValue: _viewModel.shop,
                          onChanged: (v) => _viewModel.shop = v,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          decoration: InputDecoration(labelText: loc.approvalUrl),
                          initialValue: _viewModel.approvalUrl,
                          onChanged: (v) => _viewModel.approvalUrl = v,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          decoration: InputDecoration(labelText: loc.memoOptional),
                          initialValue: _viewModel.memo,
                          onChanged: (v) => _viewModel.memo = v,
                        ),
                        const SizedBox(height: 12),
                          // セール情報編集画面: 合計容量を値の後ろに単位を付けて表示
                          Text(
                            loc.totalVolume(
                              localizeUnit(
                                  context, _viewModel.inventory?.unit ?? ''),
                              _viewModel.totalVolume.toStringAsFixed(2),
                            ),
                            style: const TextStyle(fontSize: 20),
                          ),
                        Text(
                          loc.unitPrice(_viewModel.unitPrice.toStringAsFixed(2)),
                          style: const TextStyle(fontSize: 20),
                        ),
                        const SizedBox(height: 24),
                        // 入力内容を保存するボタン
                        ElevatedButton(
                          onPressed: () async {
                            // バリデーション通過後に保存処理を実行
                            if (_viewModel.formKey.currentState!.validate()) {
                              try {
                                final info = await _viewModel.save();
                                if (!mounted) return;
                                await ScaffoldMessenger.of(context)
                                    .showSnackBar(SnackBar(content: Text(loc.saved)))
                                    .closed;
                                // 保存後は編集結果を前の画面へ渡して戻る
                                if (mounted) Navigator.pop(context, info);
                              } catch (e) {
                                if (mounted) {
                                  ScaffoldMessenger.of(context)
                                      .showSnackBar(SnackBar(content: Text(loc.saveFailed)));
                                }
                              }
                            }
                          },
                          child: Text(loc.save),
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }
}
