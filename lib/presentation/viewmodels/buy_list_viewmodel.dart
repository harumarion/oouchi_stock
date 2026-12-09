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

/// 買い物予報画面の状態を管理する ViewModel
/// カテゴリ読み込みや条件設定、リスト操作を担当する
class BuyListViewModel extends ChangeNotifier {
  /// DI ファクトリ（買い物リスト画面で利用する依存を集約）
  final DependencyFactory _factory;
  /// 在庫リポジトリ
  final InventoryRepository repository;
  /// 買い物リスト追加ユースケース
  final AddBuyItem addUsecase;
  /// 買い物リスト削除ユースケース
  final RemoveBuyItem removeUsecase;
  /// 買い物リスト監視ユースケース
  final WatchBuyItems watchUsecase;
  /// 在庫数量更新ユースケース
  final UpdateQuantity _updateQuantity;
  /// 在庫監視ユースケース
  final WatchInventory _watchInventory;
  /// 残り日数計算ユースケース
  final CalculateDaysLeft _calcDaysLeft;

  /// 買い物リストを保存するリポジトリ
  final BuyListRepository _buyRepository;

  /// 追加テキスト入力用コントローラ
  final TextEditingController itemController = TextEditingController();

  /// カテゴリ一覧
  List<Category> categories = [];
  /// 読み込み済みかどうか
  bool loaded = false;
  /// 条件設定
  BuyListConditionSettings? condition;


  StreamSubscription<List<Inventory>>? _invSub;

  /// 手動削除した在庫ID一覧
  Set<String> _ignoredIds = {};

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

  /// 買い物リストストリーム
  Stream<List<BuyItem>> get stream => watchUsecase();

  /// 手動削除した在庫ID一覧を読み込む
  Future<void> _loadIgnored() async {
    final ids = await _buyRepository.loadIgnoredIds();
    _ignoredIds = ids.toSet();
  }

  /// 初期データを読み込む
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

  /// カテゴリ更新処理
  void updateCategories(List<Category> list) {
    categories = List<Category>.from(list);
    notifyListeners();
  }

  /// 再読み込み処理
  Future<void> refresh() async {
    loaded = false;
    notifyListeners();
    await load();
  }

  /// 手動追加処理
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

  /// 在庫詳細画面やカード操作で数量を変更したときに呼ばれる
  Future<void> updateQuantity(String id, double amount, String type) async {
    await _updateQuantity(id, amount, type);
    await _buyRepository.removeIgnoredId(id);
    _ignoredIds.remove(id);
  }

  /// 在庫を監視
  Stream<Inventory?> watchInventory(String id) => _watchInventory(id);

  /// 残り日数を計算
  Future<int> calcDaysLeft(Inventory inv) => _calcDaysLeft(inv);

  /// BuyListPage でカードをスワイプして削除したときの処理
  Future<void> removeItem(BuyItem item) async {
    await removeUsecase(item);
    if (item.inventoryId != null) {
      await _buyRepository.addIgnoredId(item.inventoryId!);
      _ignoredIds.add(item.inventoryId!);
    }
  }

  @override
  void dispose() {
    _invSub?.cancel();
    itemController.dispose();
    super.dispose();
  }
}
