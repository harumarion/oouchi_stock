import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:oouchi_stock/domain/entities/buy_item.dart';
import 'package:oouchi_stock/domain/entities/inventory.dart';
import 'package:oouchi_stock/domain/usecases/add_buy_item.dart';
import 'package:oouchi_stock/domain/usecases/delete_inventory_with_relations.dart';
import 'package:oouchi_stock/domain/usecases/stocktake.dart';
import 'package:oouchi_stock/domain/usecases/update_quantity.dart';
import 'package:oouchi_stock/domain/usecases/watch_inventories.dart';
import 'package:oouchi_stock/core/di/dependency_factory.dart';

/// @brief 在庫一覧画面の1カテゴリタブ分の状態を管理する ViewModel
///
/// 検索バーによるフィルタリング、スワイプ削除、数量更新・棚卸し記録、および買い物リストへの追加を集約する。
class InventoryListViewModel extends ChangeNotifier {
  /// _factory: DI ファクトリ（在庫一覧画面で利用する依存を集約）
  final DependencyFactory _factory;

  /// category: 表示対象のカテゴリ名
  final String category;

  /// _watch: カテゴリ別在庫一覧監視ユースケース
  final WatchInventories _watch;

  /// _delete: 関連データを含めて在庫を削除するユースケース
  final DeleteInventoryWithRelations _delete;

  /// _addBuy: 買い物リスト追加ユースケース
  final AddBuyItem _addBuy;

  /// _updateQuantity: 在庫数量更新ユースケース
  final UpdateQuantity _updateQuantity;

  /// _stocktake: 棚卸し登録ユースケース
  final Stocktake _stocktake;

  /// _debounceDuration: 検索・フィルタ処理のデバウンス待機時間
  final Duration _debounceDuration;

  /// search: 検索バーに入力された検索文字列
  String search = '';

  /// controller: 検索バー用のコントローラ
  final SearchController controller = SearchController();

  /// _rawItems: Firestore から取得した最新の在庫一覧
  List<Inventory> _rawItems = const [];

  /// _filteredItems: 検索フィルタと並び替え適用後の表示用在庫一覧
  List<Inventory> _filteredItems = const [];

  /// _loading: Firestore から初期データを取得中かどうか
  bool _loading = true;

  /// _errorMessage: 読み込み失敗時のエラーメッセージ
  String? _errorMessage;

  /// _subscription: 在庫一覧ストリームの購読オブジェクト
  StreamSubscription<List<Inventory>>? _subscription;

  /// _debounceTimer: 検索入力のデバウンス用タイマー
  Timer? _debounceTimer;

  /// @brief 在庫一覧タブ用の ViewModel を生成し、在庫データの監視を開始する
  /// @param category 表示対象のカテゴリ名
  /// @param watch 差し替え用の在庫監視ユースケース
  /// @param delete 差し替え用の在庫削除ユースケース
  /// @param addBuy 差し替え用の買い物リスト追加ユースケース
  /// @param updateQuantity 差し替え用の数量更新ユースケース
  /// @param stocktake 差し替え用の棚卸しユースケース
  /// @param debounceDuration 検索デバウンス時間
  /// @param factory テスト時などに差し替え可能な DI ファクトリ
  InventoryListViewModel({
    required this.category,
    WatchInventories? watch,
    DeleteInventoryWithRelations? delete,
    AddBuyItem? addBuy,
    UpdateQuantity? updateQuantity,
    Stocktake? stocktake,
    Duration debounceDuration = const Duration(milliseconds: 160),
    DependencyFactory? factory,
  })  : _factory = factory ?? DependencyFactory.instance,
        _watch = watch ??
            (factory ?? DependencyFactory.instance).createWatchInventories(),
        _delete = delete ??
            (factory ?? DependencyFactory.instance)
                .createDeleteInventoryWithRelations(),
        _addBuy = addBuy ??
            (factory ?? DependencyFactory.instance).createAddBuyItem(),
        _updateQuantity = updateQuantity ??
            (factory ?? DependencyFactory.instance).createUpdateQuantity(),
        _stocktake = stocktake ??
            (factory ?? DependencyFactory.instance).createStocktake(),
        _debounceDuration = debounceDuration {
    _startWatch();
  }

  /// @brief フィルタ・ソート適用済みの表示用在庫リストを取得する
  /// @return 変更不可の表示用在庫リスト
  UnmodifiableListView<Inventory> get filteredItems =>
      UnmodifiableListView(_filteredItems);

  /// @brief 在庫データを読み込み中かどうかを取得する
  /// @return 読み込み中の場合 true
  bool get loading => _loading;

  /// @brief 在庫データの読み込みエラー文言を取得する
  /// @return エラーメッセージ（正常時は null）
  String? get errorMessage => _errorMessage;

  /// @brief カテゴリ別在庫ストリームの監視を開始し、取得結果をフィルタ処理へ流す
  void _startWatch() {
    _subscription?.cancel();
    _loading = true;
    _errorMessage = null;
    notifyListeners();
    _subscription = _watch(category).listen(
      (items) {
        _rawItems = items;
        _loading = false;
        _errorMessage = null;
        _applyFilters(immediate: true);
      },
      onError: (Object error, StackTrace stackTrace) {
        _loading = false;
        _errorMessage = error.toString();
        notifyListeners();
      },
    );
  }

  /// @brief 検索条件と作成日時ソートを適用して表示用リストを更新する
  /// @param immediate true の場合はデバウンス待機なしで即時反映する
  void _applyFilters({bool immediate = false}) {
    if (!immediate) {
      _debounceTimer?.cancel();
      _debounceTimer = Timer(_debounceDuration, () => _applyFilters(immediate: true));
      return;
    }

    final query = search.trim().toLowerCase();
    final filtered = _rawItems.where((inv) {
      if (query.isEmpty) {
        return true;
      }
      return inv.itemName.toLowerCase().contains(query) ||
          inv.category.toLowerCase().contains(query) ||
          inv.itemType.toLowerCase().contains(query);
    }).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    if (!listEquals(filtered, _filteredItems)) {
      _filteredItems = filtered;
    }
    notifyListeners();
  }

  /// @brief 在庫一覧画面の検索バー入力時に検索文字列を更新してフィルタを実行する
  /// @param value 入力された検索文字列
  void setSearch(String value) {
    search = value;
    _applyFilters();
  }

  /// @brief 在庫一覧画面のカード操作で対象在庫を買い物リストへ追加する
  /// @param inv 追加対象の在庫エンティティ
  /// @return 非同期処理の完了を表す Future
  Future<void> addToBuyList(Inventory inv) async {
    final item = _factory.createBuyItem(
      inv.itemName,
      inv.category,
      inv.id,
      BuyItemReason.inventory,
    );
    await _addBuy(item);
  }

  /// @brief 在庫一覧画面で数量を変更した際に在庫数量を更新し、買い物予報・リスト自動追加を評価する
  /// @param id 対象の在庫 ID
  /// @param amount 変更量
  /// @param type 更新種別（購入・消費など）
  /// @return 非同期処理の完了を表す Future
  Future<void> updateQuantity(String id, double amount, String type) async {
    await _updateQuantity(id, amount, type);
    try {
      final watchInventory = _factory.createWatchInventory();
      final watchPrice = _factory.createWatchPriceByType();
      final inv = await watchInventory(id).first;
      if (inv == null) return;
      final prices = await watchPrice(
        inv.category,
        inv.itemType,
      ).first;
      final price = prices.isNotEmpty ? prices.first : null;
      final settings = await _factory.loadPurchaseDecisionSettings();
      final decision = _factory.createPurchaseDecision(
        threshold: 2,
        settings: settings,
      );
      final prediction = _factory.createAutoAddPredictionItem(decision);
      await prediction(inv, price);
      // 在庫一覧画面で数量を変更した後、買い物リストへの自動追加も評価
      final buy = _factory.createAutoAddBuyItem(decision);
      await buy(inv, price);
    } catch (e) {
      // 自動追加失敗時はログのみ
      debugPrint('auto add prediction failed: $e');
    }
  }

  /// @brief 在庫一覧画面で棚卸し確定時に棚卸し履歴を記録し、買い物予報・リスト自動追加を評価する
  /// @param id 対象の在庫 ID
  /// @param before 棚卸し前の数量
  /// @param after 棚卸し後の数量
  /// @param diff 差分数量
  /// @return 非同期処理の完了を表す Future
  Future<void> stocktake(
    String id,
    double before,
    double after,
    double diff,
  ) async {
    await _stocktake(id, before, after, diff);
    try {
      final watchInventory = _factory.createWatchInventory();
      final watchPrice = _factory.createWatchPriceByType();
      final inv = await watchInventory(id).first;
      if (inv == null) return;
      final prices = await watchPrice(
        inv.category,
        inv.itemType,
      ).first;
      final price = prices.isNotEmpty ? prices.first : null;
      final settings = await _factory.loadPurchaseDecisionSettings();
      final decision = _factory.createPurchaseDecision(
        threshold: 2,
        settings: settings,
      );
      final prediction = _factory.createAutoAddPredictionItem(decision);
      await prediction(inv, price);
      // 棚卸し後も買い物リストへの自動追加を評価
      final buy = _factory.createAutoAddBuyItem(decision);
      await buy(inv, price);
    } catch (e) {
      debugPrint('auto add prediction failed: $e');
    }
  }

  /// @brief 在庫一覧画面でスワイプ削除などを実行した際に在庫データを削除する
  /// @param id 削除対象の在庫 ID
  /// @return 非同期処理の完了を表す Future
  Future<void> delete(String id) async {
    await _delete(id);
  }

  /// @brief ViewModel 破棄時にタイマー、監視ストリーム、検索コントローラを解放する
  @override
  void dispose() {
    _debounceTimer?.cancel();
    _subscription?.cancel();
    controller.dispose();
    super.dispose();
  }
}
