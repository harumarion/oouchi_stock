import 'package:flutter/material.dart';
import 'package:oouchi_stock/i18n/app_localizations.dart';
import 'package:oouchi_stock/presentation/pages/add_price_page.dart';
import 'package:oouchi_stock/presentation/pages/add_category_page.dart';
import 'package:oouchi_stock/presentation/widgets/settings_menu_button.dart';
import 'package:oouchi_stock/presentation/widgets/empty_state.dart';
import 'package:oouchi_stock/presentation/widgets/category_segmented_button.dart';
import 'package:oouchi_stock/presentation/viewmodels/price_list_viewmodel.dart';
import 'package:oouchi_stock/presentation/viewmodels/price_category_list_viewmodel.dart';
import 'package:oouchi_stock/presentation/pages/price_detail_page.dart';
import 'package:oouchi_stock/main.dart';
import 'package:oouchi_stock/presentation/widgets/scrolling_text.dart';
import 'package:oouchi_stock/domain/entities/price_info.dart';
import 'package:oouchi_stock/presentation/widgets/card_menu_button.dart';

/// @brief セール情報管理画面（PriceListPage）
///
/// 画面名: セール情報管理画面
/// カテゴリ切り替えボタンで対象カテゴリを選び、登録された価格情報一覧と追加FABを表示する
class PriceListPage extends StatefulWidget {
  /// @brief PriceListPage のコンストラクタ
  /// @param key ウィジェットキー
  const PriceListPage({super.key});

  /// @brief セール情報管理画面の状態管理クラスを生成する
  /// @return 生成された _PriceListPageState インスタンス
  @override
  State<PriceListPage> createState() => _PriceListPageState();
}

/// @brief PriceListPage の状態管理クラス
///
/// カテゴリ一覧の読み込みと選択中カテゴリインデックスを管理する
class _PriceListPageState extends State<PriceListPage> {
  /// _viewModel: 画面全体の状態を管理する ViewModel
  late final PriceListViewModel _viewModel;

  /// _index: SegmentedButton で選択中のカテゴリインデックス
  int _index = 0;

  /// @brief 画面初期化時に ViewModel を生成してカテゴリを読み込む
  @override
  void initState() {
    super.initState();
    _viewModel = PriceListViewModel();
    _viewModel.addListener(() {
      // カテゴリ更新時にインデックスが範囲外にならないよう調整
      if (_index >= _viewModel.categories.length) {
        _index = 0;
      }
      if (mounted) setState(() {});
    });
    _viewModel.load();
  }

  /// @brief 画面破棄時に ViewModel のリソースを解放する
  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  /// @brief セール情報管理画面のUIを構築する
  /// @param context ビルドコンテキスト
  /// @return カテゴリタブ・価格一覧・セール追加FABを含む Scaffold ウィジェット
  @override
  Widget build(BuildContext context) {
    if (!_viewModel.loaded) {
      return Scaffold(
        appBar: AppBar(title: Text(AppLocalizations.of(context)!.priceManagementTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (_viewModel.categories.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(AppLocalizations.of(context)!.priceManagementTitle)),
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
        title: Text(AppLocalizations.of(context)!.priceManagementTitle),
        actions: [
          SettingsMenuButton(
            categories: _viewModel.categories,
            onCategoriesChanged: (l) {},
            onLocaleChanged: (l) =>
                context.findAncestorStateOfType<MyAppState>()?.updateLocale(l),
            onConditionChanged: () {},
          )
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            // 共通カテゴリ切り替えウィジェットを使用
            child: CategorySegmentedButton(
              categories: _viewModel.categories,
              index: _index,
              onChanged: (i) => setState(() => _index = i),
            ),
          ),
          Expanded(
            child:
                PriceCategoryList(category: _viewModel.categories[_index].name),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'priceListFab',
        // セール情報を追加する画面へ遷移
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddPricePage()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

}

/// @brief カテゴリ別セール情報一覧ウィジェット（PriceCategoryList）
///
/// 画面名: セール情報管理画面（PriceListPage 内のカテゴリ別リスト領域）
/// 検索バー、並び替えチップ、期限切れ表示スイッチ、カードタップ詳細遷移、スワイプ削除、メニューからの買い物リスト追加を提供する
class PriceCategoryList extends StatefulWidget {
  /// category: 表示対象のカテゴリ名
  final String category;

  /// viewModel: テスト用に注入する ViewModel（通常は null）
  final PriceCategoryListViewModel? viewModel;

  /// @brief PriceCategoryList のコンストラクタ
  /// @param key ウィジェットキー
  /// @param category 表示対象のカテゴリ名
  /// @param viewModel テスト注入用 ViewModel（任意）
  const PriceCategoryList({super.key, required this.category, this.viewModel});

  /// @brief カテゴリ別セール一覧の状態管理クラスを生成する
  /// @return 生成された _PriceCategoryListState インスタンス
  @override
  State<PriceCategoryList> createState() => _PriceCategoryListState();
}

/// @brief PriceCategoryList の状態管理クラス
///
/// カテゴリ別価格リストの監視、並び替え・期限フィルタ・削除・ボトムシート操作を制御する
class _PriceCategoryListState extends State<PriceCategoryList> {
  /// _viewModel: カテゴリリストを管理する ViewModel
  late PriceCategoryListViewModel _viewModel;

  /// _removedIds: Dismissible 処理中に保持する削除済みID集合
  final Set<String> _removedIds = {};

  /// @brief 初期化時にカテゴリ別価格リストの ViewModel を生成する
  @override
  void initState() {
    super.initState();
    _viewModel = widget.viewModel ??
        PriceCategoryListViewModel(category: widget.category);
    _viewModel.addListener(() { if (mounted) setState(() {}); });
  }

  /// @brief カテゴリまたは注入 ViewModel が変更された際に ViewModel を差し替える
  /// @param oldWidget 更新前の PriceCategoryList ウィジェット
  @override
  void didUpdateWidget(covariant PriceCategoryList oldWidget) {
    super.didUpdateWidget(oldWidget);
    // カテゴリやViewModelが変更された場合は新しいものに差し替える
    if (widget.category != oldWidget.category ||
        widget.viewModel != oldWidget.viewModel) {
      _viewModel.dispose();
      _viewModel = widget.viewModel ??
          PriceCategoryListViewModel(category: widget.category)
            ..addListener(() { if (mounted) setState(() {}); });
      setState(() {});
    }
  }

  /// @brief ウィジェット破棄時に ViewModel のリソースを解放する
  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  /// @brief メニューボタン押下時に操作一覧のボトムシートを表示する
  ///
  /// セール情報管理画面では「買い物リストへ追加」のみ表示する
  /// @param context ビルドコンテキスト
  /// @param info 操作対象の価格情報エンティティ
  void _showActions(BuildContext context, PriceInfo info) {
    final loc = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 買い物リストへ追加
          ListTile(
            leading: const Icon(Icons.playlist_add),
            title: Text(loc.addToBuyList),
            onTap: () async {
              Navigator.pop(context);
              await _viewModel.addToBuyList(info);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(loc.addedBuyItem)),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  /// @brief 検索バー・価格一覧・並び替えボトムシートを組み合わせたUIを構築する
  /// @param context ビルドコンテキスト
  /// @return Column ウィジェット
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          // セール情報管理画面の検索バー。全画面で余白を統一するため
          // 16px のパディングを指定
          padding: const EdgeInsets.all(16),
          child: SearchBar(
            controller: _viewModel.controller,
            hintText: AppLocalizations.of(context)!.searchHint,
            leading: const Icon(Icons.search),
            onChanged: _viewModel.setSearch,
          ),
        ),
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(
                child: _buildListContent(context),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: _buildBottomSheet(context),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// @brief セール情報管理画面のリスト本体を構築する
  ///
  /// 取得状況に応じてローディング・エラー・空表示・価格カードリストを切り替える
  /// @param context ビルドコンテキスト
  /// @return リスト表示用ウィジェット
  Widget _buildListContent(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    if (_viewModel.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_viewModel.errorMessage != null) {
      return Center(child: Text(loc.loadError(_viewModel.errorMessage!)));
    }
    final items = _viewModel.filteredItems;
    // Firestore側で削除完了したIDは一覧から除外
    _removedIds.removeWhere((id) => items.every((e) => e.id != id));
    // スワイプ直後に除外したIDも非表示にする
    final visible = items.where((e) => !_removedIds.contains(e.id)).toList();
    if (visible.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 96),
        child: Center(child: Text(loc.noItems)),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      itemCount: visible.length,
      itemBuilder: (context, index) {
        final p = visible[index];
        // セール価格と通常価格の差額（正負をそのまま表示）
        final diff = p.salePrice - p.regularPrice;
        final diffStr = diff > 0
            ? '+${diff.toStringAsFixed(0)}'
            : diff.toStringAsFixed(0);
        return Dismissible(
          key: ValueKey(p.id),
          direction: DismissDirection.startToEnd,
          // スワイプ時に削除確認ダイアログを表示
          confirmDismiss: (_) async {
            final loc = AppLocalizations.of(context)!;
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
          // 削除処理本体
          onDismissed: (_) async {
            setState(() {
              // Dismissible アニメーション完了後に残らないようIDを記録
              _removedIds.add(p.id);
            });
            try {
              await _viewModel.delete(p.id);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(AppLocalizations.of(context)!.deleted)),
                );
              }
            } catch (_) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(AppLocalizations.of(context)!.deleteFailed)),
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
          child: Card(
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: InkWell(
              // カードタップでセール詳細画面へ遷移
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => PriceDetailPage(info: p)),
                );
              },
              child: Padding(
                // 価格情報とメニューを右側に配置し、商品名の領域を拡大する
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 商品名と品種を左側にまとめて表示するエリア
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ScrollingText(
                            '${p.itemName} / ${p.itemType}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            AppLocalizations.of(context)!.expiry(_formatDate(p.expiry)),
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    // 右側に価格情報を縦並びで表示する
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${AppLocalizations.of(context)!.regularPriceLabel(p.regularPrice.toStringAsFixed(0))} '
                          '${AppLocalizations.of(context)!.salePriceLabel(p.salePrice.toStringAsFixed(0))} '
                          '${AppLocalizations.of(context)!.priceDiffLabel(diffStr)}',
                        ),
                        Text(AppLocalizations.of(context)!.unitPrice(p.unitPrice.toStringAsFixed(2))),
                      ],
                    ),
                    // メニューボタンを価格情報の右端に配置
                    CardMenuButton(
                      onPressed: () => _showActions(context, p),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// @brief 並び替えチップと期限切れ表示スイッチを配置したボトムシートを構築する
  /// @param context ビルドコンテキスト
  /// @return 並び替え・絞り込み操作パネルの Material ウィジェット
  Widget _buildBottomSheet(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Material(
      elevation: 4,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: Text(loc.sortAlphabet),
                    selected: _viewModel.sort == 'alphabet',
                    onSelected: (_) => _viewModel.setSort('alphabet'),
                  ),
                  ChoiceChip(
                    label: Text(loc.sortUpdated),
                    selected: _viewModel.sort == 'updated',
                    onSelected: (_) => _viewModel.setSort('updated'),
                  ),
                  ChoiceChip(
                    label: Text(loc.sortUnitPrice),
                    selected: _viewModel.sort == 'unitPrice',
                    onSelected: (_) => _viewModel.setSort('unitPrice'),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(loc.showExpired),
                  Switch(
                    value: _viewModel.showExpired,
                    onChanged: _viewModel.setShowExpired,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// @brief 日付を表示用文字列（yyyy/M/d）に整形する
  /// @param d 整形対象の日時
  /// @return 年/月/日形式の文字列
  String _formatDate(DateTime d) {
    return '${d.year}/${d.month}/${d.day}';
  }
}
