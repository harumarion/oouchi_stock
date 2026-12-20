import 'dart:async';
import 'package:flutter/material.dart';
import 'package:oouchi_stock/i18n/app_localizations.dart';
import 'package:oouchi_stock/presentation/viewmodels/buy_list_viewmodel.dart';
import 'package:oouchi_stock/domain/entities/buy_item.dart';
import 'package:oouchi_stock/domain/entities/category.dart';
import 'package:oouchi_stock/presentation/widgets/settings_menu_button.dart';
import 'package:oouchi_stock/presentation/widgets/buy_list_card.dart';
import 'package:oouchi_stock/presentation/widgets/empty_state.dart';
import 'package:oouchi_stock/presentation/pages/add_category_page.dart';
// 言語変更時にアプリ全体のロケールを更新するため MyAppState を参照
import 'package:oouchi_stock/main.dart';

/// @brief 買い物リスト画面（BuyListPage）
///
/// 画面名: 買い物リスト画面（BuyListPage）
/// ボトムナビゲーションやメニューから遷移し、購入予定商品の表示・手入力追加（+ボタン）・スワイプ購入完了操作を提供する
class BuyListPage extends StatefulWidget {
  /// categories: 外部から渡されるカテゴリ一覧（任意）
  final List<Category>? categories;

  /// viewModel: テスト用に差し替え可能な ViewModel（任意）
  final BuyListViewModel? viewModel;

  /// @brief BuyListPage のコンストラクタ
  /// @param key ウィジェットキー
  /// @param categories 初期カテゴリ一覧（任意）
  /// @param viewModel 差し替え用 ViewModel（任意）
  BuyListPage({
    super.key,
    this.categories,
    this.viewModel,
  });

  /// @brief 買い物リスト画面の状態管理クラスを生成する
  /// @return 生成された BuyListPageState インスタンス
  @override
  State<BuyListPage> createState() => BuyListPageState();
}

/// @brief BuyListPage の状態クラス
///
/// 画面表示時・タブ再表示時の更新処理、検索バーからの手入力追加およびリスト描画を制御する
class BuyListPageState extends State<BuyListPage> {
  /// _viewModel: 画面状態を管理する ViewModel
  late final BuyListViewModel _viewModel;

  /// _searchController: 検索・手入力追加バー制御用コントローラ
  late final SearchController _searchController;

  /// @brief 画面初期化時に ViewModel と検索コントローラを生成し初期データを読み込む
  @override
  void initState() {
    super.initState();
    _viewModel = widget.viewModel ?? BuyListViewModel();
    _searchController = SearchController();
    _viewModel.addListener(() {
      // データ更新時に画面をリビルド
      if (mounted) setState(() {});
    });
    _viewModel.load(initialCategories: widget.categories);
  }

  /// @brief 画面が再表示されたときに最新情報を再取得する
  /// @return 再取得完了を表す Future
  Future<void> refresh() async {
    await _viewModel.refresh();
  }

  /// @brief 画面破棄時に ViewModel と検索コントローラを解放する
  @override
  void dispose() {
    _viewModel.dispose();
    _searchController.dispose();
    super.dispose();
  }

  /// @brief 買い物リスト画面のUIを構築する
  /// @param context ビルドコンテキスト
  /// @return 手入力検索バーと買い物カード一覧を含む Scaffold ウィジェット
  @override
  Widget build(BuildContext context) {
    if (!_viewModel.loaded || _viewModel.condition == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return StreamBuilder<List<BuyItem>>(
      stream: _viewModel.stream,
      builder: (context, snapshot) {
        final loc = AppLocalizations.of(context)!;
        if (!snapshot.hasData) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        var list = snapshot.data!;
        // カテゴリが存在しない場合は追加を促す画面を表示
        if (_viewModel.categories.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: Text(loc.buyList)),
            body: EmptyState(
              message: loc.noCategories,
              buttonLabel: loc.addCategory,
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
            title: Text(loc.buyList),
            actions: [
              SettingsMenuButton(
                categories: _viewModel.categories,
                onCategoriesChanged: _viewModel.updateCategories,
                onLocaleChanged: (l) =>
                    context.findAncestorStateOfType<MyAppState>()?.updateLocale(l),
                onConditionChanged: _viewModel.refresh,
              )
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                // 検索バー。商品名を入力し右端の + ボタンで手動追加
                child: SearchBar(
                  controller: _searchController,
                  // 商品追加が目的のため虫眼鏡アイコンは非表示
                  leading: const SizedBox.shrink(),
                  hintText: loc.enterItemName,
                  trailing: [
                    // 検索バー右側の + ボタン押下時、入力欄のテキストを買い物リストへ追加
                    IconButton(
                      onPressed: () async {
                        _viewModel.itemController.text = _searchController.text;
                        await _viewModel.addManualItem();
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(loc.addedBuyItem)),
                        );
                      },
                      icon: const Icon(Icons.add),
                    )
                  ],
                ),
              ),
              Expanded(
                child: list.isEmpty
                    ? EmptyState(message: loc.noBuyItems)
                    : ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          for (final item in list)
                            // 買い物カードをリスト表示
                            BuyListCard(
                              item: item,
                              categories: _viewModel.categories,
                              watchInventory: _viewModel.watchInventory,
                              calcDaysLeft: _viewModel.calcDaysLeft,
                              updateQuantity: _viewModel.updateQuantity,
                              onRemove: _viewModel.removeItem,
                            ),
                        ],
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

}
