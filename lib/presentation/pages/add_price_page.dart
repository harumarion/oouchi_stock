import 'package:flutter/material.dart';
import 'package:oouchi_stock/i18n/app_localizations.dart';
import 'package:oouchi_stock/presentation/viewmodels/add_price_viewmodel.dart';
import 'package:oouchi_stock/core/utils/input_validators.dart';
import 'package:oouchi_stock/core/utils/unit_localization.dart';
import 'package:oouchi_stock/presentation/widgets/inventory_dropdown.dart';
import 'package:oouchi_stock/presentation/pages/add_inventory_page.dart';

/// @brief セール情報追加画面（AddPricePage）
///
/// 画面名: セール情報追加画面
/// 対象商品・期限・数量・容量・通常価格・セール価格・店舗などを入力し、単価をリアルタイム計算して保存する
class AddPricePage extends StatefulWidget {
  /// @brief AddPricePage のコンストラクタ
  /// @param key ウィジェットキー
  const AddPricePage({super.key});

  /// @brief セール情報追加画面の状態管理クラスを生成する
  /// @return 生成された _AddPricePageState インスタンス
  @override
  State<AddPricePage> createState() => _AddPricePageState();
}

/// @brief AddPricePage の状態管理クラス
///
/// セール終了日のカレンダー選択・各入力フィールドの変更・保存ボタン押下イベントを管理する
class _AddPricePageState extends State<AddPricePage> {
  /// _viewModel: 画面状態を管理する ViewModel
  late final AddPriceViewModel _viewModel;

  /// _expiryController: 期限入力欄に表示する日付テキストコントローラ
  late final TextEditingController _expiryController;

  /// @brief 画面初期化時に ViewModel とセール終了日初期値を設定する
  @override
  void initState() {
    super.initState();
    // 初期表示時にセール終了日のデフォルトを設定
    _viewModel = AddPriceViewModel();
    _expiryController = TextEditingController(
      text:
          '${_viewModel.expiry.year}/${_viewModel.expiry.month}/${_viewModel.expiry.day}',
    );
    _viewModel.addListener(() {
      if (mounted) setState(() {});
    });
  }

  /// @brief 画面破棄時に ViewModel と日付コントローラを解放する
  @override
  void dispose() {
    _viewModel.dispose();
    _expiryController.dispose();
    super.dispose();
  }

  /// @brief セール情報追加画面のウィジェットツリーを構築する
  ///
  /// ユーザーが入力値を変更するたびに下部サマリーカードへ計算結果を反映する
  /// @param context ビルドコンテキスト
  /// @return 入力フォームおよび単価サマリーを含む Scaffold ウィジェット
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.priceAddTitle)),
      body: !_viewModel.loaded
          ? const Center(child: CircularProgressIndicator())
          : _viewModel.inventories.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(AppLocalizations.of(context)!.noItems),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const AddInventoryPage()),
                          );
                        },
                        child: Text(AppLocalizations.of(context)!.addItem),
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
                      label: AppLocalizations.of(context)!.itemName,
                      inventories: _viewModel.inventories,
                      value: _viewModel.inventory,
                      onChanged: (v) => setState(() => _viewModel.inventory = v),
                    ),
                    const SizedBox(height: 12),
                    // 期限入力欄。タップするとカレンダー形式のダイアログが表示される
                    TextFormField(
                      controller: _expiryController,
                      readOnly: true,
                      decoration: InputDecoration(
                        labelText: AppLocalizations.of(context)!.expiryLabel,
                        suffixIcon: const Icon(Icons.calendar_today),
                      ),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                          initialDate: _viewModel.expiry,
                        );
                        if (picked != null) {
                          setState(() {
                            _viewModel.expiry = picked;
                            _expiryController.text =
                                '${picked.year}/${picked.month}/${picked.day}';
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    // 数量入力欄。数値キーボードが表示される
                    TextFormField(
                      decoration: InputDecoration(labelText: AppLocalizations.of(context)!.count),
                      initialValue: '0',
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (v) => setState(() => _viewModel.count = double.tryParse(v) ?? 0),
                      validator: (v) => positiveNumberValidator(context, v),
                    ),
                    const SizedBox(height: 12),
                    // 容量入力欄。数値キーボードが表示される
                    TextFormField(
                      decoration: InputDecoration(labelText: AppLocalizations.of(context)!.volume),
                      initialValue: '0',
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (v) => setState(() => _viewModel.volume = double.tryParse(v) ?? 0),
                      validator: (v) => positiveNumberValidator(context, v),
                    ),
                    const SizedBox(height: 12),
                    // 通常価格入力欄。数値キーボードが表示される
                    TextFormField(
                      decoration: InputDecoration(labelText: AppLocalizations.of(context)!.regularPrice),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (v) => setState(() => _viewModel.regularPrice = double.tryParse(v) ?? 0),
                      validator: (v) => nonNegativeNumberValidator(context, v),
                    ),
                    const SizedBox(height: 12),
                    // セール価格入力欄。数値キーボードが表示される
                    TextFormField(
                      decoration: InputDecoration(labelText: AppLocalizations.of(context)!.salePrice),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (v) => setState(() => _viewModel.salePrice = double.tryParse(v) ?? 0),
                      validator: (v) => nonNegativeNumberValidator(context, v),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      decoration: InputDecoration(labelText: AppLocalizations.of(context)!.shop),
                      onChanged: (v) => _viewModel.shop = v,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      decoration: InputDecoration(labelText: AppLocalizations.of(context)!.approvalUrl),
                      onChanged: (v) => _viewModel.approvalUrl = v,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      decoration: InputDecoration(labelText: AppLocalizations.of(context)!.memoOptional),
                      onChanged: (v) => _viewModel.memo = v,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () async {
                        if (_viewModel.formKey.currentState!.validate()) {
                          try {
                            await _viewModel.save();
                            if (!mounted) return;
                            await ScaffoldMessenger.of(context)
                                .showSnackBar(SnackBar(content: Text(AppLocalizations.of(context)!.saved)))
                                .closed;
                            if (mounted) Navigator.pop(context);
                          } catch (e) {
                            debugPrint('セール情報保存失敗: $e');
                            if (mounted) {
                              ScaffoldMessenger.of(context)
                                  .showSnackBar(SnackBar(content: Text(AppLocalizations.of(context)!.saveFailed)));
                            }
                          }
                        }
                      },
                      child: Text(AppLocalizations.of(context)!.save),
                    ),
                  ],
                ),
              ),
            ),
      bottomNavigationBar: !_viewModel.loaded || _viewModel.inventories.isEmpty
          ? null
          : _buildSummaryCard(context),
    );
  }

  /// @brief 合計容量と単価を表示するサマリーカードを構築する
  /// @param context ビルドコンテキスト
  /// @return 合計容量と単価を表示する Card ウィジェット
  Widget _buildSummaryCard(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)!.totalVolume(
                localizeUnit(context, _viewModel.inventory?.unit ?? ''),
                _viewModel.totalVolume.toStringAsFixed(2),
              ),
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 4),
            Text(
              AppLocalizations.of(context)!
                  .unitPrice(_viewModel.unitPrice.toStringAsFixed(2)),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
