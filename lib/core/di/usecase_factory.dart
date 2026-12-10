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

/// @brief ユースケース生成を担当するファクトリクラス
///
/// RepositoryFactory が保持するリポジトリを用いて各種ドメインユースケースを生成する
class UsecaseFactory {
  /// @brief リポジトリファクトリを受け取るプライベートコンストラクタ
  /// @param _repositories リポジトリ生成ファクトリ
  UsecaseFactory._internal(this._repositories);

  /// instance: UsecaseFactory のシングルトンインスタンス
  static final UsecaseFactory instance =
      UsecaseFactory._internal(RepositoryFactory.instance);

  /// _repositories: ユースケース生成時に参照するリポジトリファクトリ
  final RepositoryFactory _repositories;

  /// @brief 在庫追加ユースケースを生成する
  /// @param repository 差し替え用の在庫リポジトリ（省略時は既定のリポジトリを使用）
  /// @return AddInventory ユースケース
  AddInventory createAddInventory({InventoryRepository? repository}) =>
      AddInventory(repository ?? _repositories.inventoryRepository);

  /// @brief 在庫更新ユースケースを生成する
  /// @param repository 差し替え用の在庫リポジトリ（省略時は既定のリポジトリを使用）
  /// @return UpdateInventory ユースケース
  UpdateInventory createUpdateInventory({InventoryRepository? repository}) =>
      UpdateInventory(repository ?? _repositories.inventoryRepository);

  /// @brief 関連データを含めた在庫削除ユースケースを生成する
  /// @param inventory 差し替え用の在庫リポジトリ
  /// @param price 差し替え用の価格リポジトリ
  /// @param buyList 差し替え用の買い物リストリポジトリ
  /// @param prediction 差し替え用の買い物予報リポジトリ
  /// @return DeleteInventoryWithRelations ユースケース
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

  /// @brief 在庫一覧監視ユースケースを生成する
  /// @param repository 差し替え用の在庫リポジトリ（省略時は既定のリポジトリを使用）
  /// @return WatchInventories ユースケース
  WatchInventories createWatchInventories({
    InventoryRepository? repository,
  }) =>
      WatchInventories(repository ?? _repositories.inventoryRepository);

  /// @brief 在庫単体監視ユースケースを生成する
  /// @param repository 差し替え用の在庫リポジトリ（省略時は既定のリポジトリを使用）
  /// @return WatchInventory ユースケース
  WatchInventory createWatchInventory({InventoryRepository? repository}) =>
      WatchInventory(repository ?? _repositories.inventoryRepository);

  /// @brief 在庫全件取得ユースケースを生成する
  /// @param repository 差し替え用の在庫リポジトリ（省略時は既定のリポジトリを使用）
  /// @return FetchAllInventory ユースケース
  FetchAllInventory createFetchAllInventory({
    InventoryRepository? repository,
  }) =>
      FetchAllInventory(repository ?? _repositories.inventoryRepository);

  /// @brief 在庫数量更新ユースケースを生成する
  /// @param repository 差し替え用の在庫リポジトリ（省略時は既定のリポジトリを使用）
  /// @return UpdateQuantity ユースケース
  UpdateQuantity createUpdateQuantity({InventoryRepository? repository}) =>
      UpdateQuantity(repository ?? _repositories.inventoryRepository);

  /// @brief 棚卸しユースケースを生成する
  /// @param repository 差し替え用の在庫リポジトリ（省略時は既定のリポジトリを使用）
  /// @return Stocktake ユースケース
  Stocktake createStocktake({InventoryRepository? repository}) =>
      Stocktake(repository ?? _repositories.inventoryRepository);

  /// @brief 残り日数計算ユースケースを生成する
  /// @param repository 差し替え用の在庫リポジトリ（省略時は既定のリポジトリを使用）
  /// @return CalculateDaysLeft ユースケース
  CalculateDaysLeft createCalculateDaysLeft({
    InventoryRepository? repository,
  }) =>
      CalculateDaysLeft(repository ?? _repositories.inventoryRepository);

  /// @brief 価格追加ユースケースを生成する
  /// @param repository 差し替え用の価格リポジトリ（省略時は既定のリポジトリを使用）
  /// @return AddPriceInfo ユースケース
  AddPriceInfo createAddPriceInfo({PriceRepository? repository}) =>
      AddPriceInfo(repository ?? _repositories.priceRepository);

  /// @brief 価格更新ユースケースを生成する
  /// @param repository 差し替え用の価格リポジトリ（省略時は既定のリポジトリを使用）
  /// @return UpdatePriceInfo ユースケース
  UpdatePriceInfo createUpdatePriceInfo({PriceRepository? repository}) =>
      UpdatePriceInfo(repository ?? _repositories.priceRepository);

  /// @brief 価格削除ユースケースを生成する
  /// @param repository 差し替え用の価格リポジトリ（省略時は既定のリポジトリを使用）
  /// @return DeletePriceInfo ユースケース
  DeletePriceInfo createDeletePriceInfo({PriceRepository? repository}) =>
      DeletePriceInfo(repository ?? _repositories.priceRepository);

  /// @brief カテゴリ別価格監視ユースケースを生成する
  /// @param repository 差し替え用の価格リポジトリ（省略時は既定のリポジトリを使用）
  /// @return WatchPriceByCategory ユースケース
  WatchPriceByCategory createWatchPriceByCategory({
    PriceRepository? repository,
  }) =>
      WatchPriceByCategory(repository ?? _repositories.priceRepository);

  /// @brief 種別別価格監視ユースケースを生成する
  /// @param repository 差し替え用の価格リポジトリ（省略時は既定のリポジトリを使用）
  /// @return WatchPriceByType ユースケース
  WatchPriceByType createWatchPriceByType({PriceRepository? repository}) =>
      WatchPriceByType(repository ?? _repositories.priceRepository);

  /// @brief 買い物リスト追加ユースケースを生成する
  /// @param repository 差し替え用の買い物リストリポジトリ（省略時は既定のリポジトリを使用）
  /// @return AddBuyItem ユースケース
  AddBuyItem createAddBuyItem({BuyListRepository? repository}) =>
      AddBuyItem(repository ?? _repositories.buyListRepository);

  /// @brief 買い物リスト削除ユースケースを生成する
  /// @param repository 差し替え用の買い物リストリポジトリ（省略時は既定のリポジトリを使用）
  /// @return RemoveBuyItem ユースケース
  RemoveBuyItem createRemoveBuyItem({BuyListRepository? repository}) =>
      RemoveBuyItem(repository ?? _repositories.buyListRepository);

  /// @brief 買い物リスト監視ユースケースを生成する
  /// @param repository 差し替え用の買い物リストリポジトリ（省略時は既定のリポジトリを使用）
  /// @return WatchBuyItems ユースケース
  WatchBuyItems createWatchBuyItems({BuyListRepository? repository}) =>
      WatchBuyItems(repository ?? _repositories.buyListRepository);

  /// @brief 自動買い物追加ユースケースを生成する
  /// @param decision 購入判定ロジック
  /// @param addUsecase 差し替え用の買い物リスト追加ユースケース
  /// @return AutoAddBuyItem ユースケース
  AutoAddBuyItem createAutoAddBuyItem(
    PurchaseDecision decision, {
    AddBuyItem? addUsecase,
  }) =>
      AutoAddBuyItem(addUsecase ?? createAddBuyItem(), decision);

  /// @brief 買い物予報追加ユースケースを生成する
  /// @param repository 差し替え用の買い物予報リポジトリ（省略時は既定のリポジトリを使用）
  /// @return AddPredictionItem ユースケース
  AddPredictionItem createAddPredictionItem({
    BuyPredictionRepository? repository,
  }) =>
      AddPredictionItem(repository ?? _repositories.buyPredictionRepository);

  /// @brief 買い物予報削除ユースケースを生成する
  /// @param repository 差し替え用の買い物予報リポジトリ（省略時は既定のリポジトリを使用）
  /// @return RemovePredictionItem ユースケース
  RemovePredictionItem createRemovePredictionItem({
    BuyPredictionRepository? repository,
  }) =>
      RemovePredictionItem(repository ?? _repositories.buyPredictionRepository);

  /// @brief 買い物予報監視ユースケースを生成する
  /// @param repository 差し替え用の買い物予報リポジトリ（省略時は既定のリポジトリを使用）
  /// @return WatchPredictionItems ユースケース
  WatchPredictionItems createWatchPredictionItems({
    BuyPredictionRepository? repository,
  }) =>
      WatchPredictionItems(repository ?? _repositories.buyPredictionRepository);

  /// @brief 自動予報追加ユースケースを生成する
  /// @param decision 購入判定ロジック
  /// @param addUsecase 差し替え用の買い物予報追加ユースケース
  /// @return AutoAddPredictionItem ユースケース
  AutoAddPredictionItem createAutoAddPredictionItem(
    PurchaseDecision decision, {
    AddPredictionItem? addUsecase,
  }) =>
      AutoAddPredictionItem(
        addUsecase ?? createAddPredictionItem(),
        decision,
      );

  /// @brief カテゴリ監視ユースケースを生成する
  /// @param categoryRepository 差し替え用のカテゴリリポジトリ
  /// @param settingsRepository 差し替え用のローカル設定リポジトリ
  /// @return WatchCategories ユースケース
  WatchCategories createWatchCategories({
    CategoryRepository? categoryRepository,
    SettingsRepository? settingsRepository,
  }) =>
      WatchCategories(
        categoryRepository ?? _repositories.categoryRepository,
        settingsRepository ?? _repositories.settingsRepository,
      );

  /// @brief カテゴリ追加ユースケースを生成する
  /// @param repository 差し替え用のカテゴリリポジトリ（省略時は既定のリポジトリを使用）
  /// @return AddCategory ユースケース
  AddCategory createAddCategory({CategoryRepository? repository}) =>
      AddCategory(repository ?? _repositories.categoryRepository);

  /// @brief カテゴリ更新ユースケースを生成する
  /// @param repository 差し替え用のカテゴリリポジトリ（省略時は既定のリポジトリを使用）
  /// @return UpdateCategory ユースケース
  UpdateCategory createUpdateCategory({CategoryRepository? repository}) =>
      UpdateCategory(repository ?? _repositories.categoryRepository);

  /// @brief 品種監視ユースケースを生成する
  /// @param repository 差し替え用の品種リポジトリ（省略時は既定のリポジトリを使用）
  /// @return WatchItemTypes ユースケース
  WatchItemTypes createWatchItemTypes({ItemTypeRepository? repository}) =>
      WatchItemTypes(repository ?? _repositories.itemTypeRepository);

  /// @brief アイテム種別追加ユースケースを生成する
  /// @param repository 差し替え用の品種リポジトリ（省略時は既定のリポジトリを使用）
  /// @return AddItemType ユースケース
  AddItemType createAddItemType({ItemTypeRepository? repository}) =>
      AddItemType(repository ?? _repositories.itemTypeRepository);

  /// @brief アイテム種別更新ユースケースを生成する
  /// @param repository 差し替え用の品種リポジトリ（省略時は既定のリポジトリを使用）
  /// @return UpdateItemType ユースケース
  UpdateItemType createUpdateItemType({ItemTypeRepository? repository}) =>
      UpdateItemType(repository ?? _repositories.itemTypeRepository);

  /// @brief 広告有効状態読み込みユースケースを生成する
  /// @param repository 差し替え用の広告設定リポジトリ（省略時は既定のリポジトリを使用）
  /// @return LoadAdEnabled ユースケース
  LoadAdEnabled createLoadAdEnabled({AdConfigRepository? repository}) =>
      LoadAdEnabled(repository ?? _repositories.adConfigRepository);

  /// @brief 広告有効状態保存ユースケースを生成する
  /// @param repository 差し替え用の広告設定リポジトリ（省略時は既定のリポジトリを使用）
  /// @return SaveAdEnabled ユースケース
  SaveAdEnabled createSaveAdEnabled({AdConfigRepository? repository}) =>
      SaveAdEnabled(repository ?? _repositories.adConfigRepository);
}
