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

/// 買い物予報画面。自動判定された商品をカテゴリ別に表示する。
class HomePage extends StatefulWidget {
  final List<Category>? categories;
  const HomePage({super.key, this.categories});

  @override
  State<HomePage> createState() => _HomePageState();
}

/// HomePage の状態を管理するクラス
class _HomePageState extends State<HomePage> {
  late final HomePageViewModel _viewModel;
  // カテゴリ切り替え用インデックス
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _viewModel = HomePageViewModel();
    _viewModel.addListener(() { if (mounted) setState(() {}); });
    _viewModel.loadCondition();
    _viewModel.loadCategories(widget.categories);
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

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
