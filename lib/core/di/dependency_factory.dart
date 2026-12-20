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

/// @brief アプリ全体で利用する DI コンポジションルートのハブクラス
///
/// リポジトリ・ユースケース・エンティティの各ファクトリを統合し、
/// ViewModel や UI 層へ依存オブジェクトを提供する
class DependencyFactory {
  /// @brief 各ファクトリのシングルトンを紐づけるプライベートコンストラクタ
  DependencyFactory._internal()
      : repositories = RepositoryFactory.instance,
        usecases = UsecaseFactory.instance,
        entities = EntityFactory.instance;

  /// instance: DependencyFactory のシングルトンインスタンス
  static final DependencyFactory instance = DependencyFactory._internal();

  /// repositories: リポジトリ生成ファクトリ
  final RepositoryFactory repositories;

  /// usecases: ユースケース生成ファクトリ
  final UsecaseFactory usecases;

  /// entities: エンティティ生成ファクトリ
  final EntityFactory entities;

  /// @brief 在庫リポジトリを取得する
  /// @return InventoryRepository インスタンス
  InventoryRepository get inventoryRepository =>
      repositories.inventoryRepository;

  /// @brief 価格リポジトリを取得する
  /// @return PriceRepository インスタンス
  PriceRepository get priceRepository => repositories.priceRepository;

  /// @brief 買い物リストリポジトリを取得する
  /// @return BuyListRepository インスタンス
  BuyListRepository get buyListRepository => repositories.buyListRepository;

  /// @brief 買い物予報リポジトリを取得する
  /// @return BuyPredictionRepository インスタンス
  BuyPredictionRepository get buyPredictionRepository =>
      repositories.buyPredictionRepository;

  /// @brief カテゴリリポジトリを取得する
  /// @return CategoryRepository インスタンス
  CategoryRepository get categoryRepository => repositories.categoryRepository;

  /// @brief 品種リポジトリを取得する
  /// @return ItemTypeRepository インスタンス
  ItemTypeRepository get itemTypeRepository => repositories.itemTypeRepository;

  /// @brief 広告設定リポジトリを取得する
  /// @return AdConfigRepository インスタンス
  AdConfigRepository get adConfigRepository => repositories.adConfigRepository;

  /// @brief ローカル設定リポジトリを取得する
  /// @return SettingsRepository インスタンス
  SettingsRepository get settingsRepository => repositories.settingsRepository;

  /// @brief 在庫追加ユースケースを生成する
  /// @param repository 差し替え用の在庫リポジトリ
  /// @return AddInventory ユースケース
  AddInventory createAddInventory({InventoryRepository? repository}) =>
      usecases.createAddInventory(repository: repository);

  /// @brief 在庫更新ユースケースを生成する
  /// @param repository 差し替え用の在庫リポジトリ
  /// @return UpdateInventory ユースケース
  UpdateInventory createUpdateInventory({InventoryRepository? repository}) =>
      usecases.createUpdateInventory(repository: repository);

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
      usecases.createDeleteInventoryWithRelations(
        inventory: inventory,
        price: price,
        buyList: buyList,
        prediction: prediction,
      );

  /// @brief 在庫一覧監視ユースケースを生成する
  /// @param repository 差し替え用の在庫リポジトリ
  /// @return WatchInventories ユースケース
  WatchInventories createWatchInventories({InventoryRepository? repository}) =>
      usecases.createWatchInventories(repository: repository);

  /// @brief 在庫単体監視ユースケースを生成する
  /// @param repository 差し替え用の在庫リポジトリ
  /// @return WatchInventory ユースケース
  WatchInventory createWatchInventory({InventoryRepository? repository}) =>
      usecases.createWatchInventory(repository: repository);

  /// @brief 在庫全件取得ユースケースを生成する
  /// @param repository 差し替え用の在庫リポジトリ
  /// @return FetchAllInventory ユースケース
  FetchAllInventory createFetchAllInventory({
    InventoryRepository? repository,
  }) =>
      usecases.createFetchAllInventory(repository: repository);

  /// @brief 在庫数量更新ユースケースを生成する
  /// @param repository 差し替え用の在庫リポジトリ
  /// @return UpdateQuantity ユースケース
  UpdateQuantity createUpdateQuantity({InventoryRepository? repository}) =>
      usecases.createUpdateQuantity(repository: repository);

  /// @brief 棚卸しユースケースを生成する
  /// @param repository 差し替え用の在庫リポジトリ
  /// @return Stocktake ユースケース
  Stocktake createStocktake({InventoryRepository? repository}) =>
      usecases.createStocktake(repository: repository);

  /// @brief 残り日数計算ユースケースを生成する
  /// @param repository 差し替え用の在庫リポジトリ
  /// @return CalculateDaysLeft ユースケース
  CalculateDaysLeft createCalculateDaysLeft({
    InventoryRepository? repository,
  }) =>
      usecases.createCalculateDaysLeft(repository: repository);

  /// @brief 価格追加ユースケースを生成する
  /// @param repository 差し替え用の価格リポジトリ
  /// @return AddPriceInfo ユースケース
  AddPriceInfo createAddPriceInfo({PriceRepository? repository}) =>
      usecases.createAddPriceInfo(repository: repository);

  /// @brief 価格更新ユースケースを生成する
  /// @param repository 差し替え用の価格リポジトリ
  /// @return UpdatePriceInfo ユースケース
  UpdatePriceInfo createUpdatePriceInfo({PriceRepository? repository}) =>
      usecases.createUpdatePriceInfo(repository: repository);

  /// @brief 価格削除ユースケースを生成する
  /// @param repository 差し替え用の価格リポジトリ
  /// @return DeletePriceInfo ユースケース
  DeletePriceInfo createDeletePriceInfo({PriceRepository? repository}) =>
      usecases.createDeletePriceInfo(repository: repository);

  /// @brief カテゴリ別価格監視ユースケースを生成する
  /// @param repository 差し替え用の価格リポジトリ
  /// @return WatchPriceByCategory ユースケース
  WatchPriceByCategory createWatchPriceByCategory({
    PriceRepository? repository,
  }) =>
      usecases.createWatchPriceByCategory(repository: repository);

  /// @brief 種別別価格監視ユースケースを生成する
  /// @param repository 差し替え用の価格リポジトリ
  /// @return WatchPriceByType ユースケース
  WatchPriceByType createWatchPriceByType({PriceRepository? repository}) =>
      usecases.createWatchPriceByType(repository: repository);

  /// @brief 買い物リスト追加ユースケースを生成する
  /// @param repository 差し替え用の買い物リストリポジトリ
  /// @return AddBuyItem ユースケース
  AddBuyItem createAddBuyItem({BuyListRepository? repository}) =>
      usecases.createAddBuyItem(repository: repository);

  /// @brief 買い物リスト削除ユースケースを生成する
  /// @param repository 差し替え用の買い物リストリポジトリ
  /// @return RemoveBuyItem ユースケース
  RemoveBuyItem createRemoveBuyItem({BuyListRepository? repository}) =>
      usecases.createRemoveBuyItem(repository: repository);

  /// @brief 買い物リスト監視ユースケースを生成する
  /// @param repository 差し替え用の買い物リストリポジトリ
  /// @return WatchBuyItems ユースケース
  WatchBuyItems createWatchBuyItems({BuyListRepository? repository}) =>
      usecases.createWatchBuyItems(repository: repository);

  /// @brief 自動買い物追加ユースケースを生成する
  /// @param decision 購入判定ロジック
  /// @param addUsecase 差し替え用の買い物リスト追加ユースケース
  /// @return AutoAddBuyItem ユースケース
  AutoAddBuyItem createAutoAddBuyItem(
    PurchaseDecision decision, {
    AddBuyItem? addUsecase,
  }) =>
      usecases.createAutoAddBuyItem(decision, addUsecase: addUsecase);

  /// @brief 買い物予報追加ユースケースを生成する
  /// @param repository 差し替え用の買い物予報リポジトリ
  /// @return AddPredictionItem ユースケース
  AddPredictionItem createAddPredictionItem({
    BuyPredictionRepository? repository,
  }) =>
      usecases.createAddPredictionItem(repository: repository);

  /// @brief 買い物予報削除ユースケースを生成する
  /// @param repository 差し替え用の買い物予報リポジトリ
  /// @return RemovePredictionItem ユースケース
  RemovePredictionItem createRemovePredictionItem({
    BuyPredictionRepository? repository,
  }) =>
      usecases.createRemovePredictionItem(repository: repository);

  /// @brief 買い物予報監視ユースケースを生成する
  /// @param repository 差し替え用の買い物予報リポジトリ
  /// @return WatchPredictionItems ユースケース
  WatchPredictionItems createWatchPredictionItems({
    BuyPredictionRepository? repository,
  }) =>
      usecases.createWatchPredictionItems(repository: repository);

  /// @brief 自動予報追加ユースケースを生成する
  /// @param decision 購入判定ロジック
  /// @param addUsecase 差し替え用の買い物予報追加ユースケース
  /// @return AutoAddPredictionItem ユースケース
  AutoAddPredictionItem createAutoAddPredictionItem(
    PurchaseDecision decision, {
    AddPredictionItem? addUsecase,
  }) =>
      usecases.createAutoAddPredictionItem(
        decision,
        addUsecase: addUsecase,
      );

  /// @brief カテゴリ監視ユースケースを生成する
  /// @param categoryRepository 差し替え用のカテゴリリポジトリ
  /// @param settingsRepository 差し替え用のローカル設定リポジトリ
  /// @return WatchCategories ユースケース
  WatchCategories createWatchCategories({
    CategoryRepository? categoryRepository,
    SettingsRepository? settingsRepository,
  }) =>
      usecases.createWatchCategories(
        categoryRepository: categoryRepository,
        settingsRepository: settingsRepository,
      );

  /// @brief カテゴリ追加ユースケースを生成する
  /// @param repository 差し替え用のカテゴリリポジトリ
  /// @return AddCategory ユースケース
  AddCategory createAddCategory({CategoryRepository? repository}) =>
      usecases.createAddCategory(repository: repository);

  /// @brief カテゴリ更新ユースケースを生成する
  /// @param repository 差し替え用のカテゴリリポジトリ
  /// @return UpdateCategory ユースケース
  UpdateCategory createUpdateCategory({CategoryRepository? repository}) =>
      usecases.createUpdateCategory(repository: repository);

  /// @brief 品種監視ユースケースを生成する
  /// @param repository 差し替え用の品種リポジトリ
  /// @return WatchItemTypes ユースケース
  WatchItemTypes createWatchItemTypes({ItemTypeRepository? repository}) =>
      usecases.createWatchItemTypes(repository: repository);

  /// @brief アイテム種別追加ユースケースを生成する
  /// @param repository 差し替え用の品種リポジトリ
  /// @return AddItemType ユースケース
  AddItemType createAddItemType({ItemTypeRepository? repository}) =>
      usecases.createAddItemType(repository: repository);

  /// @brief アイテム種別更新ユースケースを生成する
  /// @param repository 差し替え用の品種リポジトリ
  /// @return UpdateItemType ユースケース
  UpdateItemType createUpdateItemType({ItemTypeRepository? repository}) =>
      usecases.createUpdateItemType(repository: repository);

  /// @brief 広告有効状態読み込みユースケースを生成する
  /// @param repository 差し替え用の広告設定リポジトリ
  /// @return LoadAdEnabled ユースケース
  LoadAdEnabled createLoadAdEnabled({AdConfigRepository? repository}) =>
      usecases.createLoadAdEnabled(repository: repository);

  /// @brief 広告有効状態保存ユースケースを生成する
  /// @param repository 差し替え用の広告設定リポジトリ
  /// @return SaveAdEnabled ユースケース
  SaveAdEnabled createSaveAdEnabled({AdConfigRepository? repository}) =>
      usecases.createSaveAdEnabled(repository: repository);

  /// @brief 買い物リストアイテムエンティティを生成する
  /// @param name 商品名
  /// @param category カテゴリ名
  /// @param inventoryId 紐づく在庫ID（任意）
  /// @param reason 追加理由
  /// @return 生成した BuyItem エンティティ
  BuyItem createBuyItem(
    String name,
    String category,
    String? inventoryId,
    BuyItemReason reason,
  ) =>
      entities.createBuyItem(name, category, inventoryId, reason);

  /// @brief 購入判定ロジックを生成する
  /// @param threshold 残量判定のしきい値
  /// @param settings 購入判定設定
  /// @return 生成した PurchaseDecision インスタンス
  PurchaseDecision createPurchaseDecision({
    required double threshold,
    required PurchaseDecisionSettings settings,
  }) =>
      entities.createPurchaseDecision(
        threshold: threshold,
        settings: settings,
      );

  /// @brief 購入判定設定を読み込む
  /// @return 読み込んだ PurchaseDecisionSettings を返す Future
  Future<PurchaseDecisionSettings> loadPurchaseDecisionSettings() =>
      settingsRepository.loadPurchaseDecisionSettings();

  /// @brief 購入判定設定を保存する
  /// @param settings 保存する購入判定設定
  /// @return 保存完了を表す Future
  Future<void> savePurchaseDecisionSettings(
    PurchaseDecisionSettings settings,
  ) =>
      settingsRepository.savePurchaseDecisionSettings(settings);

  /// @brief 買い物リスト追加条件設定を読み込む
  /// @return 読み込んだ BuyListConditionSettings を返す Future
  Future<BuyListConditionSettings> loadBuyListConditionSettings() =>
      settingsRepository.loadBuyListConditionSettings();

  /// @brief 買い物リスト追加条件設定を保存する
  /// @param settings 保存する買い物リスト追加条件設定
  /// @return 保存完了を表す Future
  Future<void> saveBuyListConditionSettings(
    BuyListConditionSettings settings,
  ) =>
      settingsRepository.saveBuyListConditionSettings(settings);

  /// @brief カテゴリの並び順IDリストを読み込む
  /// @return カテゴリIDの並び順リストを返す Future
  Future<List<int>> loadCategoryOrder() =>
      settingsRepository.loadCategoryOrder();

  /// @brief カテゴリの並び順IDリストを保存する
  /// @param ids 保存するカテゴリIDの並び順リスト
  /// @return 保存完了を表す Future
  Future<void> saveCategoryOrder(List<int> ids) =>
      settingsRepository.saveCategoryOrder(ids);
}
