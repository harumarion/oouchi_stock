import 'package:flutter/material.dart';
import 'package:oouchi_stock/i18n/app_localizations.dart';
import 'package:oouchi_stock/domain/entities/category.dart';
import 'package:oouchi_stock/presentation/pages/add_category_page.dart';
import 'package:oouchi_stock/presentation/viewmodels/edit_inventory_viewmodel.dart';
import 'package:oouchi_stock/core/utils/unit_localization.dart';
import 'package:oouchi_stock/core/utils/item_type_localization.dart';
import 'package:oouchi_stock/presentation/widgets/inventory_form.dart';
import 'package:oouchi_stock/presentation/widgets/empty_state.dart';

/// @brief 商品を編集する画面（EditInventoryPage）
///
/// 画面名: 在庫編集画面
/// 既存の在庫情報（商品名・カテゴリ・品種・容量・単位・メモ）を編集し保存ボタン押下で更新する
class EditInventoryPage extends StatefulWidget {
  /// id: 編集対象の在庫ID
  final String id;

  /// itemName: 初期表示する商品名
  final String itemName;

  /// category: 初期選択されるカテゴリ
  final Category category;

  /// itemType: 初期選択される品種名
  final String itemType;

  /// quantity: 現在の在庫個数
  final double quantity;

  /// volume: 初期表示する1個あたり容量
  final double volume;

  /// unit: 初期選択される容量単位
  final String unit;

  /// note: 初期表示するメモ
  final String note;

  /// categories: テスト用に初期カテゴリを差し込むためのリスト（任意）
  final List<Category>? categories;

  /// @brief EditInventoryPage のコンストラクタ
  /// @param key ウィジェットキー
  /// @param id 在庫ID
  /// @param itemName 商品名
  /// @param category カテゴリ
  /// @param itemType 品種名
  /// @param quantity 在庫個数
  /// @param volume 容量
  /// @param unit 単位
  /// @param note メモ
  /// @param categories テスト用初期カテゴリ一覧（任意）
  const EditInventoryPage({
    super.key,
    required this.id,
    required this.itemName,
    required this.category,
    required this.itemType,
    required this.quantity,
    required this.volume,
    required this.unit,
    required this.note,
    this.categories,
  });

  /// @brief 在庫編集画面の状態管理クラスを生成する
  /// @return 生成された _EditInventoryPageState インスタンス
  @override
  State<EditInventoryPage> createState() => _EditInventoryPageState();
}

/// @brief EditInventoryPage の状態管理クラス
///
/// 初期在庫データの読み込み、入力フォーム表示および保存ボタン押下時の更新処理を制御する
class _EditInventoryPageState extends State<EditInventoryPage> {
  /// _viewModel: 画面状態を管理する ViewModel
  late final EditInventoryViewModel _viewModel;

  /// @brief 画面初期化時に ViewModel を生成して既存在庫データを読み込む
  @override
  void initState() {
    super.initState();
    _viewModel = EditInventoryViewModel()
      ..load(
        id: widget.id,
        itemName: widget.itemName,
        category: widget.category,
        itemType: widget.itemType,
        quantity: widget.quantity,
        volume: widget.volume,
        unit: widget.unit,
        note: widget.note,
        // テストから渡されたカテゴリ一覧を利用
        initialCategories: widget.categories,
      );
    _viewModel.addListener(() {
      if (mounted) setState(() {});
    });
  }

  /// @brief 保存ボタン押下時に在庫更新処理を実行する
  /// @return 保存完了を表す Future
  Future<void> _saveItem() async {
    await _viewModel.save();
  }

  /// @brief 画面破棄時に購読と ViewModel のリソースを解放する
  @override
  void dispose() {
    _viewModel.disposeSubscriptions();
    _viewModel.dispose();
    super.dispose();
  }

  /// @brief 在庫編集画面のUIを構築する
  /// @param context ビルドコンテキスト
  /// @return 読込中・空状態・編集フォームのいずれかを表示する Scaffold ウィジェット
  @override
  Widget build(BuildContext context) {
    // カテゴリがまだ読み込まれていない場合はローディング
    if (!_viewModel.categoriesLoaded) {
      return Scaffold(
        appBar: AppBar(title: Text(AppLocalizations.of(context)!.inventoryEditTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    // カテゴリが存在しない場合は追加を促す画面を表示
    if (_viewModel.categories.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(AppLocalizations.of(context)!.inventoryEditTitle)),
        body: EmptyState(
          message: AppLocalizations.of(context)!.noCategories,
          buttonLabel: AppLocalizations.of(context)!.addCategory,
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddCategoryPage()),
            );
          },
        ),
      );
    }
    // 商品編集フォームを表示
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.inventoryEditTitle)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: InventoryForm(
          viewModel: _viewModel,
          includeQuantity: false,
          onSave: () async {
            if (_viewModel.formKey.currentState!.validate()) {
              await _saveItem();
              if (mounted) Navigator.pop(context);
            }
          },
        ),
      ),
    );
  }
}
