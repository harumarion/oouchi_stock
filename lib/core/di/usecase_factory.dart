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
import 'package:oouchi_stock/core/di/repository_factory.dart';

/// ユースケース生成を担当するファクトリクラス
class UsecaseFactory {
  UsecaseFactory._internal(this._repositories);

  /// シングルトンインスタンス
  static final UsecaseFactory instance =
      UsecaseFactory._internal(RepositoryFactory.instance);

  final RepositoryFactory _repositories;

  /// 在庫追加ユースケースを生成
  AddInventory createAddInventory({InventoryRepository? repository}) =>
      AddInventory(repository ?? _repositories.inventoryRepository);

  /// 在庫更新ユースケースを生成
  UpdateInventory createUpdateInventory({InventoryRepository? repository}) =>
      UpdateInventory(repository ?? _repositories.inventoryRepository);

  /// 在庫削除ユースケースを生成
  DeleteInventoryWithRelations createDeleteInventoryWithRelations({
    InventoryRepository? inventory,
    PriceRepository? price,
    BuyListRepository? buyList,
    BuyPredictionRepository? prediction,
  }) =>
      DeleteInventoryWithRelations(
        inventory ?? _repositories.inventoryRepository,
        price ?? _repositories.priceRepository,
        buyList ?? _repositories.buyListRepository,
        prediction ?? _repositories.buyPredictionRepository,
      );

  /// 在庫一覧監視ユースケースを生成
  WatchInventories createWatchInventories({
    InventoryRepository? repository,
  }) =>
      WatchInventories(repository ?? _repositories.inventoryRepository);

  /// 在庫単体監視ユースケースを生成
  WatchInventory createWatchInventory({InventoryRepository? repository}) =>
      WatchInventory(repository ?? _repositories.inventoryRepository);

  /// 在庫全件取得ユースケースを生成
  FetchAllInventory createFetchAllInventory({
    InventoryRepository? repository,
  }) =>
      FetchAllInventory(repository ?? _repositories.inventoryRepository);

  /// 在庫数量更新ユースケースを生成
  UpdateQuantity createUpdateQuantity({InventoryRepository? repository}) =>
      UpdateQuantity(repository ?? _repositories.inventoryRepository);

  /// 棚卸しユースケースを生成
  Stocktake createStocktake({InventoryRepository? repository}) =>
      Stocktake(repository ?? _repositories.inventoryRepository);

  /// 残り日数計算ユースケースを生成
  CalculateDaysLeft createCalculateDaysLeft({
    InventoryRepository? repository,
  }) =>
      CalculateDaysLeft(repository ?? _repositories.inventoryRepository);

  /// 価格追加ユースケースを生成
  AddPriceInfo createAddPriceInfo({PriceRepository? repository}) =>
      AddPriceInfo(repository ?? _repositories.priceRepository);

  /// 価格更新ユースケースを生成
  UpdatePriceInfo createUpdatePriceInfo({PriceRepository? repository}) =>
      UpdatePriceInfo(repository ?? _repositories.priceRepository);

  /// 価格削除ユースケースを生成
  DeletePriceInfo createDeletePriceInfo({PriceRepository? repository}) =>
      DeletePriceInfo(repository ?? _repositories.priceRepository);

  /// カテゴリ別価格監視ユースケースを生成
  WatchPriceByCategory createWatchPriceByCategory({
    PriceRepository? repository,
  }) =>
      WatchPriceByCategory(repository ?? _repositories.priceRepository);

  /// 種別別価格監視ユースケースを生成
  WatchPriceByType createWatchPriceByType({PriceRepository? repository}) =>
      WatchPriceByType(repository ?? _repositories.priceRepository);

  /// 買い物リスト追加ユースケースを生成
  AddBuyItem createAddBuyItem({BuyListRepository? repository}) =>
      AddBuyItem(repository ?? _repositories.buyListRepository);

  /// 買い物リスト削除ユースケースを生成
  RemoveBuyItem createRemoveBuyItem({BuyListRepository? repository}) =>
      RemoveBuyItem(repository ?? _repositories.buyListRepository);

  /// 買い物リスト監視ユースケースを生成
  WatchBuyItems createWatchBuyItems({BuyListRepository? repository}) =>
      WatchBuyItems(repository ?? _repositories.buyListRepository);

  /// 自動買い物追加ユースケースを生成
  AutoAddBuyItem createAutoAddBuyItem(
    PurchaseDecision decision, {
    AddBuyItem? addUsecase,
  }) =>
      AutoAddBuyItem(addUsecase ?? createAddBuyItem(), decision);

  /// 買い物予報追加ユースケースを生成
  AddPredictionItem createAddPredictionItem({
    BuyPredictionRepository? repository,
  }) =>
      AddPredictionItem(repository ?? _repositories.buyPredictionRepository);

  /// 買い物予報削除ユースケースを生成
  RemovePredictionItem createRemovePredictionItem({
    BuyPredictionRepository? repository,
  }) =>
      RemovePredictionItem(repository ?? _repositories.buyPredictionRepository);

  /// 買い物予報監視ユースケースを生成
  WatchPredictionItems createWatchPredictionItems({
    BuyPredictionRepository? repository,
  }) =>
      WatchPredictionItems(repository ?? _repositories.buyPredictionRepository);

  /// 自動予報追加ユースケースを生成
  AutoAddPredictionItem createAutoAddPredictionItem(
    PurchaseDecision decision, {
    AddPredictionItem? addUsecase,
  }) =>
      AutoAddPredictionItem(
        addUsecase ?? createAddPredictionItem(),
        decision,
      );

  /// カテゴリ監視ユースケースを生成
  WatchCategories createWatchCategories({
    CategoryRepository? categoryRepository,
    SettingsRepository? settingsRepository,
  }) =>
      WatchCategories(
        categoryRepository ?? _repositories.categoryRepository,
        settingsRepository ?? _repositories.settingsRepository,
      );

  /// カテゴリ追加ユースケースを生成
  AddCategory createAddCategory({CategoryRepository? repository}) =>
      AddCategory(repository ?? _repositories.categoryRepository);

  /// カテゴリ更新ユースケースを生成
  UpdateCategory createUpdateCategory({CategoryRepository? repository}) =>
      UpdateCategory(repository ?? _repositories.categoryRepository);

  /// 品種監視ユースケースを生成
  WatchItemTypes createWatchItemTypes({ItemTypeRepository? repository}) =>
      WatchItemTypes(repository ?? _repositories.itemTypeRepository);

  /// アイテム種別追加ユースケースを生成
  AddItemType createAddItemType({ItemTypeRepository? repository}) =>
      AddItemType(repository ?? _repositories.itemTypeRepository);

  /// アイテム種別更新ユースケースを生成
  UpdateItemType createUpdateItemType({ItemTypeRepository? repository}) =>
      UpdateItemType(repository ?? _repositories.itemTypeRepository);

  /// 広告有効状態読み込みユースケースを生成
  LoadAdEnabled createLoadAdEnabled({AdConfigRepository? repository}) =>
      LoadAdEnabled(repository ?? _repositories.adConfigRepository);

  /// 広告有効状態保存ユースケースを生成
  SaveAdEnabled createSaveAdEnabled({AdConfigRepository? repository}) =>
      SaveAdEnabled(repository ?? _repositories.adConfigRepository);
}
