import 'dart:async';
import 'package:flutter/material.dart';

import 'package:oouchi_stock/core/di/dependency_factory.dart';
import 'package:oouchi_stock/domain/entities/buy_item.dart';
import 'package:oouchi_stock/domain/entities/buy_list_condition_settings.dart';
import 'package:oouchi_stock/domain/entities/category.dart';
import 'package:oouchi_stock/domain/entities/inventory.dart';
import 'package:oouchi_stock/domain/usecases/add_buy_item.dart';
import 'package:oouchi_stock/domain/usecases/calculate_days_left.dart';
import 'package:oouchi_stock/domain/usecases/remove_prediction_item.dart';
import 'package:oouchi_stock/domain/usecases/watch_categories.dart';
import 'package:oouchi_stock/domain/usecases/watch_inventory.dart';
import 'package:oouchi_stock/domain/usecases/watch_prediction_items.dart';

/// ホーム画面（買い物予報画面）の状態を管理する ViewModel
class HomePageViewModel extends ChangeNotifier {
  /// カテゴリ一覧
  List<Category> categories = [];

  /// 読み込み完了フラグ
  bool categoriesLoaded = false;

  StreamSubscription<List<Category>>? _catSub;

  /// 買い物予報条件
  BuyListConditionSettings? conditionSettings;

  /// DI ファクトリ（ホーム画面全体で利用するユースケース生成用）
  final DependencyFactory _factory;

  /// カテゴリ監視ユースケース
  final WatchCategories _watchCategories;

  /// 残り日数計算ユースケース
  final CalculateDaysLeft _calcUsecase;

  /// 在庫監視ユースケース
  final WatchInventory _watchInventory;

  /// 買い物リスト追加ユースケース
  final AddBuyItem _addBuyItem;

  /// 予報監視ユースケース
  late final WatchPredictionItems watchPrediction;

  /// 予報削除ユースケース
  late final RemovePredictionItem removePrediction;

  HomePageViewModel({DependencyFactory? factory})
      : _factory = factory ?? DependencyFactory.instance,
        _watchCategories =
            (factory ?? DependencyFactory.instance).createWatchCategories(),
        _calcUsecase =
            (factory ?? DependencyFactory.instance).createCalculateDaysLeft(),
        _watchInventory =
            (factory ?? DependencyFactory.instance).createWatchInventory(),
        _addBuyItem =
            (factory ?? DependencyFactory.instance).createAddBuyItem() {
    watchPrediction = _factory.createWatchPredictionItems();
    removePrediction = _factory.createRemovePredictionItem();
  }

  /// 検索文字列
  String search = '';

  /// 検索バーのコントローラ
  final SearchController controller = SearchController();

  /// 買い物リストへ商品を追加するユースケースを公開
  AddBuyItem get addBuyItem => _addBuyItem;

  /// ホーム画面で予報カードの「買い物リストに追加」ボタンを押したときの処理
  Future<void> addPredictionToBuyList(BuyItem item) async {
    final updated = _factory.createBuyItem(
      item.name,
      item.category,
      item.inventoryId,
      BuyItemReason.prediction,
    );
    await _addBuyItem(updated);
  }

  /// ホーム画面で予報カードをスワイプしたときの削除処理
  Future<void> removePredictionItem(BuyItem item) async {
    await removePrediction(item);
  }

  /// 在庫を監視
  Stream<Inventory?> watchInventory(String id) => _watchInventory(id);

  /// 設定画面から戻った際などにカテゴリリストを更新する
  void updateCategories(List<Category> list) {
    categories = List<Category>.from(list);
    categoriesLoaded = true;
    notifyListeners();
  }

  /// 検索文字列を更新
  void setSearch(String value) {
    search = value;
    notifyListeners();
  }

  /// カテゴリ情報を読み込む
  Future<void> loadCategories(List<Category>? initial) async {
    await _catSub?.cancel();
    if (initial != null && initial.isNotEmpty) {
      categories = await _watchCategories.applyOrder(initial);
      categoriesLoaded = true;
      notifyListeners();
    } else {
      _catSub = _watchCategories().listen(
        (list) {
          categories = list;
          categoriesLoaded = true;
          notifyListeners();
        },
        onError: (e, s) {
          debugPrint('HomePageViewModel.loadCategories failed: $e\n$s');
          categoriesLoaded = true;
          notifyListeners();
        },
      );
    }
  }

  /// 買い物予報条件を読み込む
  Future<void> loadCondition() async {
    final s = await _factory.loadBuyListConditionSettings();
    conditionSettings = s;
    notifyListeners();
  }

  /// 残り日数を計算
  Future<int> calcDaysLeft(Inventory inv) => _calcUsecase(inv);

  @override
  void dispose() {
    _catSub?.cancel();
    controller.dispose();
    super.dispose();
  }
}
