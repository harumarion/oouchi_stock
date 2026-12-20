import 'package:flutter/material.dart';
import 'package:oouchi_stock/core/di/repository_factory.dart';
import 'package:oouchi_stock/domain/entities/buy_item.dart';
import 'package:oouchi_stock/domain/entities/buy_list_condition_settings.dart';
import 'package:oouchi_stock/domain/entities/category.dart';
import 'package:oouchi_stock/domain/entities/history_entry.dart';
import 'package:oouchi_stock/domain/entities/inventory.dart';
import 'package:oouchi_stock/domain/entities/item_type.dart';
import 'package:oouchi_stock/domain/entities/price_info.dart';
import 'package:oouchi_stock/domain/entities/purchase_decision_settings.dart';
import 'package:oouchi_stock/domain/repositories/ad_config_repository.dart';
import 'package:oouchi_stock/domain/repositories/buy_list_repository.dart';
import 'package:oouchi_stock/domain/repositories/buy_prediction_repository.dart';
import 'package:oouchi_stock/domain/repositories/category_repository.dart';
import 'package:oouchi_stock/domain/repositories/inventory_repository.dart';
import 'package:oouchi_stock/domain/repositories/item_type_repository.dart';
import 'package:oouchi_stock/domain/repositories/price_repository.dart';
import 'package:oouchi_stock/domain/repositories/settings_repository.dart';
import 'package:oouchi_stock/i18n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// ウィジェットテスト用の MaterialApp ラッパー（ローカライズ設定済み）
Widget wrapWithApp(Widget child, {Locale locale = const Locale('ja')}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  );
}

/// クリーンアーキテクチャ用の共通 Fake リポジトリを RepositoryFactory に設定する
void setupCleanArchitectureTest({
  FakeInventoryRepository? inventoryRepository,
  FakePriceRepository? priceRepository,
  FakeBuyListRepository? buyListRepository,
  FakeBuyPredictionRepository? buyPredictionRepository,
  FakeCategoryRepository? categoryRepository,
  FakeItemTypeRepository? itemTypeRepository,
  FakeAdConfigRepository? adConfigRepository,
  FakeSettingsRepository? settingsRepository,
}) {
  SharedPreferences.setMockInitialValues({});
  RepositoryFactory.instance.configureForTest(
    inventoryRepository: inventoryRepository ?? FakeInventoryRepository(),
    priceRepository: priceRepository ?? FakePriceRepository(),
    buyListRepository: buyListRepository ?? FakeBuyListRepository(),
    buyPredictionRepository:
        buyPredictionRepository ?? FakeBuyPredictionRepository(),
    categoryRepository: categoryRepository ?? FakeCategoryRepository(),
    itemTypeRepository: itemTypeRepository ?? FakeItemTypeRepository(),
    adConfigRepository: adConfigRepository ?? FakeAdConfigRepository(),
    settingsRepository: settingsRepository ?? FakeSettingsRepository(),
  );
}

/// テスト用の在庫リポジトリ Fake
class FakeInventoryRepository implements InventoryRepository {
  final List<Inventory> items;
  final Map<String, List<HistoryEntry>> histories = {};

  FakeInventoryRepository([List<Inventory>? initial])
      : items = initial ?? [];

  @override
  Stream<List<Inventory>> watchByCategory(String category) => Stream.value(
        items.where((e) => e.category == category).toList(),
      );

  @override
  Future<List<Inventory>> fetchAll() async => List<Inventory>.from(items);

  @override
  Future<String> addInventory(Inventory inventory) async {
    items.add(inventory);
    return inventory.id;
  }

  @override
  Future<void> updateQuantity(String id, double amount, String type) async {}

  @override
  Future<void> updateInventory(Inventory inventory) async {
    final idx = items.indexWhere((e) => e.id == inventory.id);
    if (idx >= 0) items[idx] = inventory;
  }

  @override
  Stream<Inventory?> watchInventory(String inventoryId) {
    final matched = items.where((e) => e.id == inventoryId);
    return Stream.value(matched.isNotEmpty ? matched.first : null);
  }

  @override
  Stream<List<HistoryEntry>> watchHistory(String inventoryId) =>
      Stream.value(histories[inventoryId] ?? []);

  @override
  Future<void> stocktake(
      String id, double before, double after, double diff) async {}

  @override
  Future<void> deleteInventory(String id) async {
    items.removeWhere((e) => e.id == id);
  }

  @override
  Stream<List<Inventory>> watchNeedsBuy(double threshold) => Stream.value(
        items.where((e) => e.totalVolume <= threshold).toList(),
      );
}

/// テスト用の価格リポジトリ Fake
class FakePriceRepository implements PriceRepository {
  final List<PriceInfo> items;

  FakePriceRepository([List<PriceInfo>? initial]) : items = initial ?? [];

  @override
  Future<String> addPriceInfo(PriceInfo info) async {
    items.add(info);
    return info.id;
  }

  @override
  Future<void> updatePriceInfo(PriceInfo info) async {
    final idx = items.indexWhere((e) => e.id == info.id);
    if (idx >= 0) items[idx] = info;
  }

  @override
  Stream<List<PriceInfo>> watchByCategory(String category) => Stream.value(
        items.where((e) => e.category == category).toList(),
      );

  @override
  Stream<List<PriceInfo>> watchByType(String category, String itemType) =>
      Stream.value(
        items
            .where((e) => e.category == category && e.itemType == itemType)
            .toList(),
      );

  @override
  Future<void> deletePriceInfo(String id) async {
    items.removeWhere((e) => e.id == id);
  }

  @override
  Future<void> deleteByInventoryId(String inventoryId) async {
    items.removeWhere((e) => e.inventoryId == inventoryId);
  }
}

/// テスト用の買い物リストリポジトリ Fake
class FakeBuyListRepository implements BuyListRepository {
  final List<BuyItem> items;
  final List<String> ignoredIds = [];

  FakeBuyListRepository([List<BuyItem>? initial]) : items = initial ?? [];

  @override
  Stream<List<BuyItem>> watchItems() => Stream.value(List<BuyItem>.from(items));

  @override
  Future<void> addItem(BuyItem item) async {
    if (!items.any((e) => e.key == item.key)) {
      items.add(item);
    }
  }

  @override
  Future<void> removeItem(BuyItem item) async {
    items.removeWhere((e) => e.key == item.key);
  }

  @override
  Future<void> addIgnoredId(String id) async {
    if (!ignoredIds.contains(id)) ignoredIds.add(id);
  }

  @override
  Future<void> removeIgnoredId(String id) async {
    ignoredIds.remove(id);
  }

  @override
  Future<List<String>> loadIgnoredIds() async => List<String>.from(ignoredIds);

  @override
  Future<void> removeItemsByInventoryId(String inventoryId) async {
    items.removeWhere((e) => e.inventoryId == inventoryId);
  }
}

/// テスト用の買い物予報リポジトリ Fake
class FakeBuyPredictionRepository implements BuyPredictionRepository {
  final List<BuyItem> items;

  FakeBuyPredictionRepository([List<BuyItem>? initial]) : items = initial ?? [];

  @override
  Stream<List<BuyItem>> watchItems() => Stream.value(List<BuyItem>.from(items));

  @override
  Future<void> addItem(BuyItem item) async {
    if (!items.any((e) => e.key == item.key)) {
      items.add(item);
    }
  }

  @override
  Future<void> removeItem(BuyItem item) async {
    items.removeWhere((e) => e.key == item.key);
  }

  @override
  Future<void> removeItemsByInventoryId(String inventoryId) async {
    items.removeWhere((e) => e.inventoryId == inventoryId);
  }
}

/// テスト用のカテゴリリポジトリ Fake
class FakeCategoryRepository implements CategoryRepository {
  final List<Category> items;

  FakeCategoryRepository([List<Category>? initial]) : items = initial ?? [];

  @override
  Stream<List<Category>> watchCategories() =>
      Stream.value(List<Category>.from(items));

  @override
  Future<List<Category>> fetchCategories() async =>
      List<Category>.from(items);

  @override
  Future<String> addCategory(Category category) async {
    items.add(category);
    return category.id.toString();
  }

  @override
  Future<void> updateCategory(Category category) async {
    final idx = items.indexWhere((e) => e.id == category.id);
    if (idx >= 0) items[idx] = category;
  }

  @override
  Future<void> deleteCategory(int categoryId) async {
    items.removeWhere((e) => e.id == categoryId);
  }
}

/// テスト用の品種リポジトリ Fake
class FakeItemTypeRepository implements ItemTypeRepository {
  final List<ItemType> items;

  FakeItemTypeRepository([List<ItemType>? initial]) : items = initial ?? [];

  @override
  Stream<List<ItemType>> watchItemTypes() =>
      Stream.value(List<ItemType>.from(items));

  @override
  Future<List<ItemType>> fetchItemTypes() async => List<ItemType>.from(items);

  @override
  Future<String> addItemType(ItemType itemType) async {
    items.add(itemType);
    return itemType.id.toString();
  }

  @override
  Future<void> updateItemType(ItemType itemType) async {
    final idx = items.indexWhere((e) => e.id == itemType.id);
    if (idx >= 0) items[idx] = itemType;
  }

  @override
  Future<void> deleteItemType(int itemTypeId) async {
    items.removeWhere((e) => e.id == itemTypeId);
  }

  @override
  Future<void> insertDefaultsIfEmpty() async {}
}

/// テスト用の広告設定リポジトリ Fake
class FakeAdConfigRepository implements AdConfigRepository {
  bool enabled;

  FakeAdConfigRepository({this.enabled = false});

  @override
  Future<bool> loadEnabled() async => enabled;

  @override
  Future<void> saveEnabled(bool enabled) async {
    this.enabled = enabled;
  }
}

/// テスト用の設定リポジトリ Fake
class FakeSettingsRepository implements SettingsRepository {
  List<int> categoryOrder = [];
  BuyListConditionSettings buyCondition = const BuyListConditionSettings(
    type: BuyListConditionType.threshold,
    threshold: 0,
    days: 7,
  );
  PurchaseDecisionSettings decisionSettings = const PurchaseDecisionSettings(
    cautiousDays: 3,
    bestTimeDays: 3,
    discountPercent: 10.0,
  );

  @override
  Future<List<int>> loadCategoryOrder() async => List<int>.from(categoryOrder);

  @override
  Future<void> saveCategoryOrder(List<int> ids) async {
    categoryOrder = List<int>.from(ids);
  }

  @override
  Future<BuyListConditionSettings> loadBuyListConditionSettings() async =>
      buyCondition;

  @override
  Future<void> saveBuyListConditionSettings(
      BuyListConditionSettings settings) async {
    buyCondition = settings;
  }

  @override
  Future<PurchaseDecisionSettings> loadPurchaseDecisionSettings() async =>
      decisionSettings;

  @override
  Future<void> savePurchaseDecisionSettings(
      PurchaseDecisionSettings settings) async {
    decisionSettings = settings;
  }
}
