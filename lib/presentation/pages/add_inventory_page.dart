import 'package:flutter/material.dart';
import 'package:oouchi_stock/i18n/app_localizations.dart';
import 'package:oouchi_stock/domain/entities/category.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:oouchi_stock/presentation/widgets/settings_menu_button.dart';
import 'package:oouchi_stock/main.dart';
import 'package:oouchi_stock/presentation/pages/add_category_page.dart';
import 'package:oouchi_stock/presentation/viewmodels/add_inventory_viewmodel.dart';
import 'package:oouchi_stock/presentation/widgets/inventory_form.dart';
import 'package:oouchi_stock/presentation/widgets/empty_state.dart';

/// @brief 商品を追加する画面（AddInventoryPage）
///
/// 画面名: 在庫追加画面
/// 新規商品のカテゴリ・品種・個数・容量・単位・メモを入力して保存する画面
class AddInventoryPage extends StatefulWidget {
  /// categories: 外部から渡される初期カテゴリ一覧（任意）
  final List<Category>? categories;

  /// @brief AddInventoryPage のコンストラクタ
  /// @param key ウィジェットキー
  /// @param categories 初期カテゴリ一覧（任意）
  const AddInventoryPage({super.key, this.categories});

  /// @brief 在庫追加画面の状態管理クラスを生成する
  /// @return 生成された _AddInventoryPageState インスタンス
  @override
  State<AddInventoryPage> createState() => _AddInventoryPageState();
}

/// @brief AddInventoryPage の状態管理クラス
///
/// カテゴリ読込・フォーム入力・保存ボタン押下時の登録処理およびエラー表示を制御する
class _AddInventoryPageState extends State<AddInventoryPage> {
  /// _viewModel: 画面の状態を管理する ViewModel
  late final AddInventoryViewModel _viewModel;

  /// @brief 画面初期化時に ViewModel を生成してカテゴリを読み込む
  @override
  void initState() {
    super.initState();
    _viewModel = AddInventoryViewModel()..load(widget.categories);
    _viewModel.addListener(() {
      if (mounted) setState(() {});
    });
  }

  /// @brief 画面破棄時に購読と ViewModel のリソースを解放する
  @override
  void dispose() {
    _viewModel.disposeSubscriptions();
    _viewModel.dispose();
    super.dispose();
  }

  /// @brief 在庫追加画面のUIを構築する
  /// @param context ビルドコンテキスト
  /// @return 読込中・空状態・在庫入力フォームのいずれかを表示する Scaffold ウィジェット
  @override
  Widget build(BuildContext context) {
    if (!_viewModel.categoriesLoaded) {
      return Scaffold(
        appBar: AppBar(title: Text(AppLocalizations.of(context)!.inventoryAddTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (_viewModel.categories.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(AppLocalizations.of(context)!.inventoryAddTitle)),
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
    // 画面のレイアウトを構築
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.inventoryAddTitle),
        actions: [
          // 設定メニュー。買い物リスト画面と同じ内容を表示
          SettingsMenuButton(
            categories: _viewModel.categories,
            onCategoriesChanged: (l) => setState(() => _viewModel.categories = List.from(l)),
            onLocaleChanged: (l) =>
                context.findAncestorStateOfType<MyAppState>()?.updateLocale(l),
            onConditionChanged: () {},
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: InventoryForm(
          viewModel: _viewModel,
          includeQuantity: true,
          quantity: _viewModel.quantity,
          onQuantityChanged: _viewModel.changeQuantity,
          onSave: () async {
            if (_viewModel.formKey.currentState!.validate()) {
              final ctx = context;
              try {
                await _viewModel.save();
                if (!ctx.mounted) return;
                final snackBar = ScaffoldMessenger.of(ctx).showSnackBar(
                  SnackBar(content: Text(AppLocalizations.of(ctx)!.saved)),
                );
                await snackBar.closed;
                if (!ctx.mounted) return;
                if (Navigator.of(ctx).canPop()) {
                  Navigator.pop(ctx);
                } else {
                  setState(() {
                    _viewModel.formKey.currentState?.reset();
                    _viewModel.resetFields();
                  });
                }
              } on FirebaseException catch (e) {
                debugPrint('在庫保存失敗: ${e.message ?? e.code}');
                if (ctx.mounted) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    SnackBar(
                      content: Text(
                          '${AppLocalizations.of(ctx)!.saveFailed}: ${e.message ?? e.code}'),
                    ),
                  );
                }
              } catch (e) {
                debugPrint('在庫保存失敗: $e');
                if (ctx.mounted) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    SnackBar(content: Text(AppLocalizations.of(ctx)!.saveFailed)),
                  );
                }
              }
            }
          },
        ),
      ),
    );
  }
}
