import 'package:flutter/material.dart';
import 'package:oouchi_stock/i18n/app_localizations.dart';
import 'package:oouchi_stock/presentation/pages/add_category_page.dart';
import "package:oouchi_stock/domain/entities/category.dart";
import "package:oouchi_stock/domain/entities/buy_item.dart";
import 'package:oouchi_stock/presentation/widgets/settings_menu_button.dart';
import 'package:oouchi_stock/presentation/widgets/prediction_card.dart';
import 'package:oouchi_stock/presentation/widgets/empty_state.dart';
import 'package:oouchi_stock/presentation/widgets/category_segmented_button.dart';
import 'package:oouchi_stock/main.dart';
import 'package:oouchi_stock/presentation/viewmodels/home_page_viewmodel.dart';

/// @brief 買い物予報画面（HomePage）
///
/// 画面名: 買い物予報画面（ホーム画面）
/// 設定された予報条件に基づき購入を推奨する商品をカテゴリ別・検索キーワードで絞り込み表示する
class HomePage extends StatefulWidget {
  /// categories: 外部から渡される初期カテゴリ一覧（任意）
  final List<Category>? categories;

  /// @brief HomePage のコンストラクタ
  /// @param key ウィジェットキー
  /// @param categories 初期カテゴリ一覧（任意）
  const HomePage({super.key, this.categories});

  /// @brief 買い物予報画面の状態管理クラスを生成する
  /// @return 生成された _HomePageState インスタンス
  @override
  State<HomePage> createState() => _HomePageState();
}

/// @brief HomePage の状態管理クラス
///
/// 予報条件・カテゴリ読み込み、カテゴリ切り替えや検索フィルタリングを制御する
class _HomePageState extends State<HomePage> {
  /// _viewModel: 買い物予報画面の状態とストリームを管理する ViewModel
  late final HomePageViewModel _viewModel;

  /// _index: カテゴリ切り替え用 SegmentedButton の選択インデックス
  int _index = 0;

  /// @brief 画面初期化時に予報条件とカテゴリを読み込む
  @override
  void initState() {
    super.initState();
    _viewModel = HomePageViewModel();
    _viewModel.addListener(() { if (mounted) setState(() {}); });
    _viewModel.loadCondition();
    _viewModel.loadCategories(widget.categories);
  }

  /// @brief 画面破棄時に ViewModel のリソースを解放する
  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  /// @brief 買い物予報画面のUIを構築する
  /// @param context ビルドコンテキスト
  /// @return カテゴリタブ・検索バー・予報カード一覧を含む Scaffold ウィジェット
  @override
  Widget build(BuildContext context) {
    if (!_viewModel.categoriesLoaded) {
      return Scaffold(
        appBar: AppBar(title: Text(AppLocalizations.of(context)!.buyListTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (_viewModel.categories.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(AppLocalizations.of(context)!.buyListTitle)),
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
    if (_viewModel.conditionSettings == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return StreamBuilder<List<BuyItem>>(
      stream: _viewModel.watchPrediction(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final items = snapshot.data!;
        if (items.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: Text(AppLocalizations.of(context)!.buyListTitle)),
            body: EmptyState(message: AppLocalizations.of(context)!.noBuyItems),
          );
        }
        final map = {for (final c in _viewModel.categories) c.name: <BuyItem>[]};
        for (final item in items) {
          map[item.category]?.add(item);
        }
        return Scaffold(
          appBar: AppBar(
            title: Text(AppLocalizations.of(context)!.buyListTitle),
            actions: [
              SettingsMenuButton(
                categories: _viewModel.categories,
                onCategoriesChanged: _viewModel.updateCategories,
                onLocaleChanged: (l) =>
                    context.findAncestorStateOfType<MyAppState>()?.updateLocale(l),
                onConditionChanged: _viewModel.loadCondition,
              )
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                // 共通カテゴリ切り替えボタンを表示
                child: CategorySegmentedButton(
                  categories: _viewModel.categories,
                  index: _index,
                  // カテゴリ選択時に表示リストを更新
                  onChanged: (i) => setState(() => _index = i),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                // 買い物予報検索用 SearchBar。画面遷移せずに入力文字列で検索する
                child: SearchBar(
                  controller: _viewModel.controller,
                  hintText: AppLocalizations.of(context)!.searchHint,
                  leading: const Icon(Icons.search),
                  // 入力時にフィルター文字列を更新
                  onChanged: _viewModel.setSearch,
                ),
              ),
              Expanded(
                child: map[_viewModel.categories[_index].name]!
                        .where((e) =>
                            e.name.contains(_viewModel.search) ||
                            e.category.contains(_viewModel.search))
                        .isEmpty
                    ? EmptyState(
                        message: AppLocalizations.of(context)!.noBuyItems,
                      )
                    : ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          for (final item in map[_viewModel.categories[_index].name]!
                              .where((e) =>
                                  e.name.contains(_viewModel.search) ||
                                  e.category.contains(_viewModel.search)))
                            PredictionCard(
                              item: item,
                              categories: _viewModel.categories,
                              watchInventory: _viewModel.watchInventory,
                              addToBuyList: _viewModel.addPredictionToBuyList,
                              removePrediction: _viewModel.removePredictionItem,
                              calcDaysLeft: _viewModel.calcDaysLeft,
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
