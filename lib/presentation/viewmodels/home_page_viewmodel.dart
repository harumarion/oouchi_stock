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

/// @brief ホーム画面（買い物予報画面 / HomePage）の状態を管理する ViewModel
///
/// カテゴリ読み込み、検索フィルタ、買い物予報一覧の監視・削除、買い物リストへの追加を担当する。
class HomePageViewModel extends ChangeNotifier {
  /// categories: 表示順適用済みのカテゴリ一覧
  List<Category> categories = [];

  /// categoriesLoaded: カテゴリ一覧の読み込みが完了したかどうか
  bool categoriesLoaded = false;

  /// _catSub: カテゴリ監視ストリームの購読オブジェクト
  StreamSubscription<List<Category>>? _catSub;

  /// conditionSettings: 買い物予報条件の設定値
  BuyListConditionSettings? conditionSettings;

  /// _factory: DI ファクトリ（ホーム画面全体で利用するユースケース生成用）
  final DependencyFactory _factory;

  /// _watchCategories: カテゴリ監視ユースケース
  final WatchCategories _watchCategories;

  /// _calcUsecase: 残り日数計算ユースケース
  final CalculateDaysLeft _calcUsecase;

  /// _watchInventory: 在庫監視ユースケース
  final WatchInventory _watchInventory;

  /// _addBuyItem: 買い物リスト追加ユースケース
  final AddBuyItem _addBuyItem;

  /// watchPrediction: 買い物予報監視ユースケース
  late final WatchPredictionItems watchPrediction;

  /// removePrediction: 買い物予報削除ユースケース
  late final RemovePredictionItem removePrediction;

  /// @brief ホーム画面用の ViewModel を生成し、予報関連ユースケースを初期化する
  /// @param factory テスト時などに差し替え可能な DI ファクトリ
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

  /// search: 検索バーに入力された検索文字列
  String search = '';

  /// controller: 検索バー用のコントローラ
  final SearchController controller = SearchController();

  /// @brief 買い物リストへ商品を追加するユースケースを取得する
  /// @return 買い物リスト追加ユースケース
  AddBuyItem get addBuyItem => _addBuyItem;

  /// @brief ホーム画面で予報カードの「買い物リストに追加」ボタンを押した際に買い物リストへ追加する
  /// @param item 買い物リストへ追加する予報アイテム
  /// @return 非同期処理の完了を表す Future
  Future<void> addPredictionToBuyList(BuyItem item) async {
    final updated = _factory.createBuyItem(
      item.name,
      item.category,
      item.inventoryId,
      BuyItemReason.prediction,
    );
    await _addBuyItem(updated);
  }

  /// @brief ホーム画面で予報カードをスワイプした際に予報アイテムを削除する
  /// @param item 削除対象の予報アイテム
  /// @return 非同期処理の完了を表す Future
  Future<void> removePredictionItem(BuyItem item) async {
    await removePrediction(item);
  }

  /// @brief 指定 ID の在庫情報を監視するストリームを取得する
  /// @param id 監視対象の在庫 ID
  /// @return 在庫情報（存在しない場合は null）のストリーム
  Stream<Inventory?> watchInventory(String id) => _watchInventory(id);

  /// @brief 設定画面から戻った際などにカテゴリリストを更新して画面へ通知する
  /// @param list 更新後のカテゴリ一覧
  void updateCategories(List<Category> list) {
    categories = List<Category>.from(list);
    categoriesLoaded = true;
    notifyListeners();
  }

  /// @brief ホーム画面の検索バー入力時に検索文字列を更新して画面へ通知する
  /// @param value 入力された検索文字列
  void setSearch(String value) {
    search = value;
    notifyListeners();
  }

  /// @brief ホーム画面の初期表示時にカテゴリ情報を読み込み、監視を開始する
  /// @param initial 呼び出し元から引き継ぐ初期カテゴリ一覧
  /// @return 非同期処理の完了を表す Future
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

  /// @brief 買い物予報条件の設定値を読み込み、画面へ通知する
  /// @return 非同期処理の完了を表す Future
  Future<void> loadCondition() async {
    final s = await _factory.loadBuyListConditionSettings();
    conditionSettings = s;
    notifyListeners();
  }

  /// @brief 在庫情報から残り日数を計算する
  /// @param inv 計算対象の在庫エンティティ
  /// @return 推定残り日数
  Future<int> calcDaysLeft(Inventory inv) => _calcUsecase(inv);

  /// @brief ViewModel 破棄時にカテゴリ監視ストリームと検索コントローラを解放する
  @override
  void dispose() {
    _catSub?.cancel();
    controller.dispose();
    super.dispose();
  }
}
