import 'package:flutter/material.dart';
import 'package:oouchi_stock/i18n/app_localizations.dart';
import 'package:oouchi_stock/presentation/pages/add_category_page.dart';
import 'package:oouchi_stock/presentation/pages/add_inventory_page.dart';
import 'package:oouchi_stock/presentation/pages/inventory_detail_page.dart';
import 'package:oouchi_stock/presentation/widgets/inventory_card.dart';
import 'package:oouchi_stock/presentation/widgets/settings_menu_button.dart';
import 'package:oouchi_stock/presentation/widgets/empty_state.dart';
import 'package:oouchi_stock/presentation/widgets/category_segmented_button.dart';
import 'package:oouchi_stock/main.dart';
import 'package:oouchi_stock/domain/entities/category.dart';
import 'package:oouchi_stock/domain/entities/inventory.dart';
import 'package:oouchi_stock/presentation/viewmodels/inventory_page_viewmodel.dart';
import 'package:oouchi_stock/presentation/viewmodels/inventory_list_viewmodel.dart';

/// @brief 在庫一覧画面（InventoryPage）
///
/// 画面名: 在庫一覧画面
/// カテゴリごとに SegmentedButton で切り替え、在庫検索・一覧表示・詳細遷移・追加FAB押下イベントを管理する
class InventoryPage extends StatefulWidget {
  /// categories: 起動時に受け取るカテゴリ一覧。null の場合は Firestore から取得する
  final List<Category>? categories;

  /// @brief InventoryPage のコンストラクタ
  /// @param key ウィジェットキー
  /// @param categories 初期カテゴリ一覧（任意）
  const InventoryPage({super.key, this.categories});

  /// @brief 在庫一覧画面の状態管理クラスを生成する
  /// @return 生成された InventoryPageState インスタンス
  @override
  State<InventoryPage> createState() => InventoryPageState();
}

/// @brief InventoryPage の状態クラス
///
/// タブ表示・カテゴリインデックス管理・画面再表示時のデータ最新化を制御する
class InventoryPageState extends State<InventoryPage> {
  /// _viewModel: 画面全体の状態を管理する ViewModel
  late final InventoryPageViewModel _viewModel;

  /// _index: SegmentedButton で選択中のカテゴリインデックス
  int _index = 0;

  /// @brief 画面が再表示された際にカテゴリ一覧を最新化する
  /// @return 最新化完了を表す Future
  Future<void> refresh() async {
    await _viewModel.refresh();
  }

  /// @brief 画面初期化時に ViewModel を生成してカテゴリを読み込む
  @override
  void initState() {
    super.initState();
    _viewModel = InventoryPageViewModel();
    _viewModel.addListener(() {
      // カテゴリ削除時にインデックスが範囲外にならないよう調整
      if (_index >= _viewModel.categories.length) {
        _index = 0;
      }
      if (mounted) setState(() {});
    });
    _viewModel.loadCategories(widget.categories);
  }

  /// @brief 画面破棄時に ViewModel のリソースを解放する
  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  /// @brief 在庫一覧画面のUIを構築する
  /// @param context ビルドコンテキスト
  /// @return カテゴリ切り替えボタン・在庫リスト・追加FABを含む Scaffold ウィジェット
  @override
  Widget build(BuildContext context) {
    // 画面描画。カテゴリが読み込まれるまではローディングを表示
    if (!_viewModel.categoriesLoaded) {
      return Scaffold(
        // 画面名を在庫一覧に固定
        appBar: AppBar(title: Text(AppLocalizations.of(context)!.inventoryList)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    // カテゴリがまだ存在しない場合は案内テキストと追加ボタンを表示
    if (_viewModel.categories.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(AppLocalizations.of(context)!.inventoryList)),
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
    return Scaffold(
          appBar: AppBar(
            // 上部タイトルを在庫一覧にする
            // 他画面と同様に左寄せ表示にするため centerTitle を false に設定
            title: Text(AppLocalizations.of(context)!.inventoryList),
            centerTitle: false,
            actions: [
              // 設定のみを表示する統一メニュー
              SettingsMenuButton(
                categories: _viewModel.categories,
                onCategoriesChanged: _viewModel.updateCategories,
                onLocaleChanged: (l) =>
                    context.findAncestorStateOfType<MyAppState>()?.updateLocale(l),
                onConditionChanged: () {},
              )
            ],
          ),
          body: Column(
            children: [
              Padding(
                // 在庫一覧画面のカテゴリ切り替えボタン。全画面で余白を統一するため
                // 横16pxのパディングに変更
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: CategorySegmentedButton(
                  categories: _viewModel.categories,
                  index: _index,
                  onChanged: (i) => setState(() => _index = i),
                ),
              ),
              Expanded(
                child: InventoryList(
                  // カテゴリ変更時に状態をリセットするためキーを指定
                  key: ValueKey(_viewModel.categories[_index].id),
                  category: _viewModel.categories[_index].name,
                  categories: _viewModel.categories,
                ),
              ),
            ],
          ),
          // 画面右下のプラスボタンを押すと商品追加画面を開く
          floatingActionButton: FloatingActionButton(
            // 在庫一覧画面専用のヒーロータグ
            heroTag: 'inventoryFab',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddInventoryPage(categories: _viewModel.categories),
                ),
              );
            },
            child: const Icon(Icons.add),
          ),
        );
  }
}

/// @brief 指定カテゴリの在庫を一覧表示するウィジェット（InventoryList）
///
/// 画面名: 在庫一覧画面（InventoryPage 内のリスト領域）
/// 検索バーによる絞り込み、右スワイプによる在庫削除確認、カードタップによる詳細遷移を提供する
class InventoryList extends StatefulWidget {
  /// category: 表示対象となるカテゴリ名
  final String category;

  /// categories: 詳細画面遷移時に渡すカテゴリ一覧
  final List<Category> categories;

  /// @brief InventoryList のコンストラクタ
  /// @param key ウィジェットキー
  /// @param category 表示対象カテゴリ名
  /// @param categories カテゴリ一覧
  const InventoryList({super.key, required this.category, required this.categories});

  /// @brief 在庫リストウィジェットの状態管理クラスを生成する
  /// @return 生成された _InventoryListState インスタンス
  @override
  State<InventoryList> createState() => _InventoryListState();
}

/// @brief InventoryList の状態管理クラス
///
/// カテゴリ別在庫リストの取得、検索絞り込み、削除アニメーション中の除外管理を制御する
class _InventoryListState extends State<InventoryList> {
  /// _viewModel: リスト表示を制御する ViewModel
  late final InventoryListViewModel _viewModel;

  /// _removedIds: Dismissible のアニメーション中に一時保持する削除済み在庫ID集合
  final Set<String> _removedIds = {};

  /// @brief ウィジェット破棄時に ViewModel のリソースを解放する
  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  /// @brief 初期化時にカテゴリ別在庫リスト用の ViewModel を生成する
  @override
  void initState() {
    super.initState();
    _viewModel = InventoryListViewModel(category: widget.category)
      ..addListener(() {
        if (mounted) setState(() {});
      });
  }

  /// @brief カテゴリ変更時に ViewModel を再生成して監視ストリームを切り替える
  /// @param oldWidget 更新前の InventoryList ウィジェット
  @override
  void didUpdateWidget(covariant InventoryList oldWidget) {
    super.didUpdateWidget(oldWidget);
    // カテゴリが変更されたときは ViewModel を再生成してストリームを更新
    if (oldWidget.category != widget.category) {
      _viewModel.dispose();
      _viewModel = InventoryListViewModel(category: widget.category)
        ..addListener(() {
          if (mounted) setState(() {});
        });
    }
  }

  /// @brief 検索バーと在庫カード一覧のスクロールビューを構築する
  /// @param context ビルドコンテキスト
  /// @return 検索バーおよび在庫リストを含む CustomScrollView ウィジェット
  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    // 在庫一覧画面で検索や削除操作後のリストを再構成する
    final items = _viewModel.filteredItems;
    _removedIds.removeWhere((id) => items.every((e) => e.id != id));
    final visible = items.where((e) => !_removedIds.contains(e.id)).toList();

    return CustomScrollView(
      slivers: [
        // 他画面と同じ検索バーを SliverToBoxAdapter で表示
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SearchBar(
              controller: _viewModel.controller,
              hintText: AppLocalizations.of(context)!.searchHint,
              leading: const Icon(Icons.search),
              onChanged: _viewModel.setSearch,
            ),
          ),
        ),
        if (_viewModel.loading)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_viewModel.errorMessage != null)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Text(loc.loadError(_viewModel.errorMessage!)),
            ),
          )
        else if (visible.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: Text(loc.noItems)),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final inv = visible[index];
                  return Dismissible(
                    key: ValueKey(inv.id),
                    direction: DismissDirection.startToEnd,
                    confirmDismiss: (_) async {
                      final res = await showDialog<bool>(
                        context: context,
                        builder: (_) => AlertDialog(
                          content: Text(loc.deleteConfirm),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: Text(loc.cancel),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: Text(loc.delete),
                            ),
                          ],
                        ),
                      );
                      return res ?? false;
                    },
                    onDismissed: (_) async {
                      setState(() {
                        _removedIds.add(inv.id);
                      });
                      try {
                        await _viewModel.delete(inv.id);
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(loc.deleteFailed),
                            ),
                          );
                        }
                      }
                    },
                    background: Container(
                      color: Colors.red,
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.only(left: 16),
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    child: InventoryCard(
                      inventory: inv,
                      updateQuantity: _viewModel.updateQuantity,
                      stocktake: _viewModel.stocktake,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => InventoryDetailPage(
                              inventoryId: inv.id,
                              categories: widget.categories,
                            ),
                          ),
                        );
                      },
                      onAddToList: () async {
                        await _viewModel.addToBuyList(inv);
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(loc.addedBuyItem),
                            ),
                          );
                        }
                      },
                    ),
                  );
                },
                childCount: visible.length,
              ),
            ),
          ),
      ],
    );
  }
}
