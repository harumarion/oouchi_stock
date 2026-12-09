import 'package:oouchi_stock/domain/entities/buy_item.dart';
import 'package:oouchi_stock/domain/entities/buy_list_condition_settings.dart';
import 'package:oouchi_stock/domain/entities/purchase_decision_settings.dart';
import 'package:oouchi_stock/domain/repositories/ad_config_repository.dart';
import 'package:oouchi_stock/domain/repositories/buy_list_repository.dart';
import 'package:oouchi_stock/domain/repositories/buy_prediction_repository.dart';
import 'package:oouchi_stock/domain/repositories/category_repository.dart';
import 'package:oouchi_stock/domain/repositories/inventory_repository.dart';
import 'package:oouchi_stock/domain/repositories/item_type_repository.dart';
import 'package:oouchi_stock/domain/repositories/price_repository.dart';
import 'package:oouchi_stock/domain/repositories/settings_repository.dart';
import 'package:oouchi_stock/domain/usecases/add_buy_item.dart';
import 'package:oouchi_stock/domain/usecases/add_category.dart';
import 'package:oouchi_stock/domain/usecases/add_inventory.dart';
import 'package:oouchi_stock/domain/usecases/add_item_type.dart';
import 'package:oouchi_stock/domain/usecases/add_prediction_item.dart';
import 'package:oouchi_stock/domain/usecases/add_price_info.dart';
import 'package:oouchi_stock/domain/usecases/auto_add_buy_item.dart';
import 'package:oouchi_stock/domain/usecases/auto_add_prediction_item.dart';
import 'package:oouchi_stock/domain/usecases/calculate_days_left.dart';
import 'package:oouchi_stock/domain/usecases/delete_inventory_with_relations.dart';
import 'package:oouchi_stock/domain/usecases/delete_price_info.dart';
import 'package:oouchi_stock/domain/usecases/fetch_all_inventory.dart';
import 'package:oouchi_stock/domain/usecases/load_ad_enabled.dart';
import 'package:oouchi_stock/domain/usecases/purchase_decision.dart';
import 'package:oouchi_stock/domain/usecases/remove_buy_item.dart';
import 'package:oouchi_stock/domain/usecases/remove_prediction_item.dart';
import 'package:oouchi_stock/domain/usecases/save_ad_enabled.dart';
import 'package:oouchi_stock/domain/usecases/stocktake.dart';
import 'package:oouchi_stock/domain/usecases/update_category.dart';
import 'package:oouchi_stock/domain/usecases/update_inventory.dart';
import 'package:oouchi_stock/domain/usecases/update_item_type.dart';
import 'package:oouchi_stock/domain/usecases/update_price_info.dart';
import 'package:oouchi_stock/domain/usecases/update_quantity.dart';
import 'package:oouchi_stock/domain/usecases/watch_buy_items.dart';
import 'package:oouchi_stock/domain/usecases/watch_categories.dart';
import 'package:oouchi_stock/domain/usecases/watch_inventories.dart';
import 'package:oouchi_stock/domain/usecases/watch_inventory.dart';
import 'package:oouchi_stock/domain/usecases/watch_item_types.dart';
import 'package:oouchi_stock/domain/usecases/watch_prediction_items.dart';
import 'package:oouchi_stock/domain/usecases/watch_price_by_category.dart';
import 'package:oouchi_stock/domain/usecases/watch_price_by_type.dart';
import 'package:oouchi_stock/core/di/entity_factory.dart';
import 'package:oouchi_stock/core/di/repository_factory.dart';
import 'package:oouchi_stock/core/di/usecase_factory.dart';

/// アプリ全体で利用する DI コンポジションルートのハブ
class DependencyFactory {
  DependencyFactory._internal()
      : repositories = RepositoryFactory.instance,
        usecases = UsecaseFactory.instance,
        entities = EntityFactory.instance;

  /// シングルトンインスタンス
  static final DependencyFactory instance = DependencyFactory._internal();

  /// リポジトリ生成ファクトリ
  final RepositoryFactory repositories;

  /// ユースケース生成ファクトリ
  final UsecaseFactory usecases;

  /// エンティティ生成ファクトリ
  final EntityFactory entities;

  InventoryRepository get inventoryRepository =>
      repositories.inventoryRepository;
  PriceRepository get priceRepository => repositories.priceRepository;
  BuyListRepository get buyListRepository => repositories.buyListRepository;
  BuyPredictionRepository get buyPredictionRepository =>
      repositories.buyPredictionRepository;
  CategoryRepository get categoryRepository => repositories.categoryRepository;
  ItemTypeRepository get itemTypeRepository => repositories.itemTypeRepository;
  AdConfigRepository get adConfigRepository => repositories.adConfigRepository;
  SettingsRepository get settingsRepository => repositories.settingsRepository;

  AddInventory createAddInventory({InventoryRepository? repository}) =>
      usecases.createAddInventory(repository: repository);
  UpdateInventory createUpdateInventory({InventoryRepository? repository}) =>
      usecases.createUpdateInventory(repository: repository);
  DeleteInventoryWithRelations createDeleteInventoryWithRelations({
    InventoryRepository? inventory,
    PriceRepository? price,
    BuyListRepository? buyList,
    BuyPredictionRepository? prediction,
  }) =>
      usecases.createDeleteInventoryWithRelations(
        inventory: inventory,
        price: price,
        buyList: buyList,
        prediction: prediction,
      );
  WatchInventories createWatchInventories({InventoryRepository? repository}) =>
      usecases.createWatchInventories(repository: repository);
  WatchInventory createWatchInventory({InventoryRepository? repository}) =>
      usecases.createWatchInventory(repository: repository);
  FetchAllInventory createFetchAllInventory({
    InventoryRepository? repository,
  }) =>
      usecases.createFetchAllInventory(repository: repository);
  UpdateQuantity createUpdateQuantity({InventoryRepository? repository}) =>
      usecases.createUpdateQuantity(repository: repository);
  Stocktake createStocktake({InventoryRepository? repository}) =>
      usecases.createStocktake(repository: repository);
  CalculateDaysLeft createCalculateDaysLeft({
    InventoryRepository? repository,
  }) =>
      usecases.createCalculateDaysLeft(repository: repository);
  AddPriceInfo createAddPriceInfo({PriceRepository? repository}) =>
      usecases.createAddPriceInfo(repository: repository);
  UpdatePriceInfo createUpdatePriceInfo({PriceRepository? repository}) =>
      usecases.createUpdatePriceInfo(repository: repository);
  DeletePriceInfo createDeletePriceInfo({PriceRepository? repository}) =>
      usecases.createDeletePriceInfo(repository: repository);
  WatchPriceByCategory createWatchPriceByCategory({
    PriceRepository? repository,
  }) =>
      usecases.createWatchPriceByCategory(repository: repository);
  WatchPriceByType createWatchPriceByType({PriceRepository? repository}) =>
      usecases.createWatchPriceByType(repository: repository);
  AddBuyItem createAddBuyItem({BuyListRepository? repository}) =>
      usecases.createAddBuyItem(repository: repository);
  RemoveBuyItem createRemoveBuyItem({BuyListRepository? repository}) =>
      usecases.createRemoveBuyItem(repository: repository);
  WatchBuyItems createWatchBuyItems({BuyListRepository? repository}) =>
      usecases.createWatchBuyItems(repository: repository);
  AutoAddBuyItem createAutoAddBuyItem(
    PurchaseDecision decision, {
    AddBuyItem? addUsecase,
  }) =>
      usecases.createAutoAddBuyItem(decision, addUsecase: addUsecase);
  AddPredictionItem createAddPredictionItem({
    BuyPredictionRepository? repository,
  }) =>
      usecases.createAddPredictionItem(repository: repository);
  RemovePredictionItem createRemovePredictionItem({
    BuyPredictionRepository? repository,
  }) =>
      usecases.createRemovePredictionItem(repository: repository);
  WatchPredictionItems createWatchPredictionItems({
    BuyPredictionRepository? repository,
  }) =>
      usecases.createWatchPredictionItems(repository: repository);
  AutoAddPredictionItem createAutoAddPredictionItem(
    PurchaseDecision decision, {
    AddPredictionItem? addUsecase,
  }) =>
      usecases.createAutoAddPredictionItem(
        decision,
        addUsecase: addUsecase,
      );
  WatchCategories createWatchCategories({
    CategoryRepository? categoryRepository,
    SettingsRepository? settingsRepository,
  }) =>
      usecases.createWatchCategories(
        categoryRepository: categoryRepository,
        settingsRepository: settingsRepository,
      );
  AddCategory createAddCategory({CategoryRepository? repository}) =>
      usecases.createAddCategory(repository: repository);
  UpdateCategory createUpdateCategory({CategoryRepository? repository}) =>
      usecases.createUpdateCategory(repository: repository);
  WatchItemTypes createWatchItemTypes({ItemTypeRepository? repository}) =>
      usecases.createWatchItemTypes(repository: repository);
  AddItemType createAddItemType({ItemTypeRepository? repository}) =>
      usecases.createAddItemType(repository: repository);
  UpdateItemType createUpdateItemType({ItemTypeRepository? repository}) =>
      usecases.createUpdateItemType(repository: repository);
  LoadAdEnabled createLoadAdEnabled({AdConfigRepository? repository}) =>
      usecases.createLoadAdEnabled(repository: repository);
  SaveAdEnabled createSaveAdEnabled({AdConfigRepository? repository}) =>
      usecases.createSaveAdEnabled(repository: repository);

  BuyItem createBuyItem(
    String name,
    String category,
    String? inventoryId,
    BuyItemReason reason,
  ) =>
      entities.createBuyItem(name, category, inventoryId, reason);

  PurchaseDecision createPurchaseDecision({
    required double threshold,
    required PurchaseDecisionSettings settings,
  }) =>
      entities.createPurchaseDecision(
        threshold: threshold,
        settings: settings,
      );

  Future<PurchaseDecisionSettings> loadPurchaseDecisionSettings() =>
      settingsRepository.loadPurchaseDecisionSettings();

  Future<void> savePurchaseDecisionSettings(
    PurchaseDecisionSettings settings,
  ) =>
      settingsRepository.savePurchaseDecisionSettings(settings);

  Future<BuyListConditionSettings> loadBuyListConditionSettings() =>
      settingsRepository.loadBuyListConditionSettings();

  Future<void> saveBuyListConditionSettings(
    BuyListConditionSettings settings,
  ) =>
      settingsRepository.saveBuyListConditionSettings(settings);

  Future<List<int>> loadCategoryOrder() =>
      settingsRepository.loadCategoryOrder();

  Future<void> saveCategoryOrder(List<int> ids) =>
      settingsRepository.saveCategoryOrder(ids);
}
