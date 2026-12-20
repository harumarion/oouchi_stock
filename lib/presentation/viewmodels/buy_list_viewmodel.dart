import 'dart:async';
import 'package:flutter/material.dart';

import 'package:oouchi_stock/core/di/dependency_factory.dart';
import 'package:oouchi_stock/domain/entities/buy_item.dart';
import 'package:oouchi_stock/domain/entities/buy_list_condition_settings.dart';
import 'package:oouchi_stock/domain/entities/category.dart';
import 'package:oouchi_stock/domain/entities/inventory.dart';
import 'package:oouchi_stock/domain/repositories/buy_list_repository.dart';
import 'package:oouchi_stock/domain/repositories/inventory_repository.dart';
import 'package:oouchi_stock/domain/usecases/add_buy_item.dart';
import 'package:oouchi_stock/domain/usecases/buy_list_strategy.dart';
import 'package:oouchi_stock/domain/usecases/calculate_days_left.dart';
import 'package:oouchi_stock/domain/usecases/remove_buy_item.dart';
import 'package:oouchi_stock/domain/usecases/update_quantity.dart';
import 'package:oouchi_stock/domain/usecases/watch_buy_items.dart';
import 'package:oouchi_stock/domain/usecases/watch_inventory.dart';

/// @brief 買い物リスト画面（BuyListPage）の状態を管理する ViewModel
///
/// カテゴリ読み込みや条件設定、買い物リストの手動追加・削除、在庫数量更新を担当する。
class BuyListViewModel extends ChangeNotifier {
  /// _factory: DI ファクトリ（買い物リスト画面で利用する依存を集約）
  final DependencyFactory _factory;

  /// repository: 在庫リポジトリ
  final InventoryRepository repository;

  /// addUsecase: 買い物リスト追加ユースケース
  final AddBuyItem addUsecase;

  /// removeUsecase: 買い物リスト削除ユースケース
  final RemoveBuyItem removeUsecase;

  /// watchUsecase: 買い物リスト監視ユースケース
  final WatchBuyItems watchUsecase;

  /// _updateQuantity: 在庫数量更新ユースケース
  final UpdateQuantity _updateQuantity;

  /// _watchInventory: 在庫監視ユースケース
  final WatchInventory _watchInventory;

  /// _calcDaysLeft: 残り日数計算ユースケース
  final CalculateDaysLeft _calcDaysLeft;

  /// _buyRepository: 買い物リストおよび無視リストを保存するリポジトリ
  final BuyListRepository _buyRepository;

  /// itemController: 手動追加テキスト入力用コントローラ
  final TextEditingController itemController = TextEditingController();

  /// categories: 表示順適用済みのカテゴリ一覧
  List<Category> categories = [];

  /// loaded: 初期データの読み込みが完了したかどうか
  bool loaded = false;

  /// condition: 買い物リスト自動追加の条件設定
  BuyListConditionSettings? condition;

  /// _invSub: 条件に合致した在庫を監視するストリーム購読
  StreamSubscription<List<Inventory>>? _invSub;

  /// _ignoredIds: 手動削除して自動追加対象から除外した在庫 ID 一覧
  Set<String> _ignoredIds = {};

  /// @brief 買い物リスト画面用の ViewModel を生成するファクトリコンストラクタ
  /// @param repository 差し替え用の在庫リポジトリ
  /// @param buyRepository 差し替え用の買い物リストリポジトリ
  /// @param addUsecase 差し替え用の買い物リスト追加ユースケース
  /// @param removeUsecase 差し替え用の買い物リスト削除ユースケース
  /// @param watchUsecase 差し替え用の買い物リスト監視ユースケース
  /// @param updateQuantity 差し替え用の在庫数量更新ユースケース
  /// @param watchInventory 差し替え用の在庫監視ユースケース
  /// @param calcDaysLeft 差し替え用の残り日数計算ユースケース
  /// @param factory テスト時などに利用する DI ファクトリ
  /// @return 初期化された BuyListViewModel インスタンス
  factory BuyListViewModel({
    InventoryRepository? repository,
    BuyListRepository? buyRepository,
    AddBuyItem? addUsecase,
    RemoveBuyItem? removeUsecase,
    WatchBuyItems? watchUsecase,
    UpdateQuantity? updateQuantity,
    WatchInventory? watchInventory,
    CalculateDaysLeft? calcDaysLeft,
    DependencyFactory? factory,
  }) {
    final dep = factory ?? DependencyFactory.instance;
    final invRepo = repository ?? dep.inventoryRepository;
    final buyRepo = buyRepository ?? dep.buyListRepository;
    return BuyListViewModel._(
      factory: dep,
      repository: invRepo,
      buyRepository: buyRepo,
      addUsecase:
          addUsecase ?? dep.createAddBuyItem(repository: buyRepo),
      removeUsecase:
          removeUsecase ?? dep.createRemoveBuyItem(repository: buyRepo),
      watchUsecase:
          watchUsecase ?? dep.createWatchBuyItems(repository: buyRepo),
      updateQuantity:
          updateQuantity ?? dep.createUpdateQuantity(repository: invRepo),
      watchInventory:
          watchInventory ?? dep.createWatchInventory(repository: invRepo),
      calcDaysLeft:
          calcDaysLeft ?? dep.createCalculateDaysLeft(repository: invRepo),
    );
  }

  /// @brief 依存関係を受け取って BuyListViewModel を初期化する内部コンストラクタ
  /// @param factory DI ファクトリ
  /// @param repository 在庫リポジトリ
  /// @param buyRepository 買い物リストリポジトリ
  /// @param addUsecase 買い物リスト追加ユースケース
  /// @param removeUsecase 買い物リスト削除ユースケース
  /// @param watchUsecase 買い物リスト監視ユースケース
  /// @param updateQuantity 在庫数量更新ユースケース
  /// @param watchInventory 在庫監視ユースケース
  /// @param calcDaysLeft 残り日数計算ユースケース
  BuyListViewModel._({
    required DependencyFactory factory,
    required this.repository,
    required BuyListRepository buyRepository,
    required this.addUsecase,
    required this.removeUsecase,
    required this.watchUsecase,
    required UpdateQuantity updateQuantity,
    required WatchInventory watchInventory,
    required CalculateDaysLeft calcDaysLeft,
  })  : _factory = factory,
        _buyRepository = buyRepository,
        _updateQuantity = updateQuantity,
        _watchInventory = watchInventory,
        _calcDaysLeft = calcDaysLeft;

  /// @brief 買い物リスト一覧を監視するストリームを取得する
  /// @return 買い物アイテム一覧のストリーム
  Stream<List<BuyItem>> get stream => watchUsecase();

  /// @brief 手動削除された在庫 ID 一覧をリポジトリから読み込む
  /// @return 非同期処理の完了を表す Future
  Future<void> _loadIgnored() async {
    final ids = await _buyRepository.loadIgnoredIds();
    _ignoredIds = ids.toSet();
  }

  /// @brief 買い物リスト画面の初期表示時にカテゴリ・条件設定・在庫監視を読み込む
  /// @param initialCategories 呼び出し元から渡される初期カテゴリ一覧
  /// @return 非同期処理の完了を表す Future
  Future<void> load({List<Category>? initialCategories}) async {
    try {
      await _invSub?.cancel();
      final watchCategories = _factory.createWatchCategories();
      if (initialCategories != null && initialCategories.isNotEmpty) {
        categories = await watchCategories.applyOrder(initialCategories);
      } else {
        final rawCategories = await _factory.categoryRepository.fetchCategories();
        categories = await watchCategories.applyOrder(rawCategories);
      }
      condition = await _factory.loadBuyListConditionSettings();
      // 在庫一覧の監視に備えて手動削除IDを読み込み
      await _loadIgnored();
      loaded = true;
      notifyListeners();
      final strategy = createStrategy(condition!);
      // 条件に合致した在庫を監視し、買い物リストへ自動追加
      _invSub = strategy.watch(repository).listen((list) async {
        for (final inv in list) {
          if (_ignoredIds.contains(inv.id)) continue;
          final item = _factory.createBuyItem(
            inv.itemName,
            inv.category,
            inv.id,
            BuyItemReason.autoCautious,
          );
          await addUsecase(item);
        }
      });
    } catch (e, s) {
      debugPrint('BuyListViewModel.load failed: $e\n$s');
      loaded = true;
      notifyListeners();
    }
  }

  /// @brief 設定画面などから戻った際にカテゴリ一覧を更新して画面へ通知する
  /// @param list 更新後のカテゴリ一覧
  void updateCategories(List<Category> list) {
    categories = List<Category>.from(list);
    notifyListeners();
  }

  /// @brief 買い物リスト画面の引っ張り更新時などに初期データを再読み込みする
  /// @return 非同期処理の完了を表す Future
  Future<void> refresh() async {
    loaded = false;
    notifyListeners();
    await load();
  }

  /// @brief 買い物リスト画面の追加フォームから入力された商品名を手動で買い物リストへ追加する
  /// @return 非同期処理の完了を表す Future
  Future<void> addManualItem() async {
    final text = itemController.text.trim();
    if (text.isEmpty) return;
    final item = _factory.createBuyItem(
      text,
      '',
      null,
      BuyItemReason.manual,
    );
    await addUsecase(item);
    itemController.clear();
  }

  /// @brief 在庫詳細画面やカード操作で数量を変更した際に在庫数更新と無視リスト解除を行う
  /// @param id 対象の在庫 ID
  /// @param amount 変更量
  /// @param type 更新種別（購入・消費など）
  /// @return 非同期処理の完了を表す Future
  Future<void> updateQuantity(String id, double amount, String type) async {
    await _updateQuantity(id, amount, type);
    await _buyRepository.removeIgnoredId(id);
    _ignoredIds.remove(id);
  }

  /// @brief 指定 ID の在庫情報を監視するストリームを取得する
  /// @param id 監視対象の在庫 ID
  /// @return 在庫情報（存在しない場合は null）のストリーム
  Stream<Inventory?> watchInventory(String id) => _watchInventory(id);

  /// @brief 在庫情報から残り日数を計算する
  /// @param inv 計算対象の在庫エンティティ
  /// @return 推定残り日数
  Future<int> calcDaysLeft(Inventory inv) => _calcDaysLeft(inv);

  /// @brief 買い物リスト画面でカードをスワイプして削除した際にリストから削除し無視リストへ登録する
  /// @param item 削除対象の買い物アイテム
  /// @return 非同期処理の完了を表す Future
  Future<void> removeItem(BuyItem item) async {
    await removeUsecase(item);
    if (item.inventoryId != null) {
      await _buyRepository.addIgnoredId(item.inventoryId!);
      _ignoredIds.add(item.inventoryId!);
    }
  }

  /// @brief ViewModel 破棄時に在庫監視ストリームと入力コントローラを解放する
  @override
  void dispose() {
    _invSub?.cancel();
    itemController.dispose();
    super.dispose();
  }
}
