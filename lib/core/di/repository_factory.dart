import 'package:oouchi_stock/data/repositories/ad_config_repository_impl.dart';
import 'package:oouchi_stock/data/repositories/buy_list_repository_impl.dart';
import 'package:oouchi_stock/data/repositories/buy_prediction_repository_impl.dart';
import 'package:oouchi_stock/data/repositories/category_repository_impl.dart';
import 'package:oouchi_stock/data/repositories/inventory_repository_impl.dart';
import 'package:oouchi_stock/data/repositories/item_type_repository_impl.dart';
import 'package:oouchi_stock/data/repositories/price_repository_impl.dart';
import 'package:oouchi_stock/data/repositories/settings_repository_impl.dart';
import 'package:oouchi_stock/domain/repositories/ad_config_repository.dart';
import 'package:oouchi_stock/domain/repositories/buy_list_repository.dart';
import 'package:oouchi_stock/domain/repositories/buy_prediction_repository.dart';
import 'package:oouchi_stock/domain/repositories/category_repository.dart';
import 'package:oouchi_stock/domain/repositories/inventory_repository.dart';
import 'package:oouchi_stock/domain/repositories/item_type_repository.dart';
import 'package:oouchi_stock/domain/repositories/price_repository.dart';
import 'package:oouchi_stock/domain/repositories/settings_repository.dart';

/// @brief リポジトリをまとめて生成・キャッシュするコンポジションルート用ファクトリクラス
///
/// アプリ全体で利用する各種リポジトリ実装の遅延生成およびテスト時の差し替えを提供する
class RepositoryFactory {
  /// @brief 外部からの直接インスタンス化を防ぐプライベートコンストラクタ
  RepositoryFactory._internal();

  /// instance: RepositoryFactory のシングルトンインスタンス
  static final RepositoryFactory instance = RepositoryFactory._internal();

  /// _inventoryRepository: 在庫リポジトリのキャッシュインスタンス
  InventoryRepository? _inventoryRepository;

  /// _priceRepository: 価格リポジトリのキャッシュインスタンス
  PriceRepository? _priceRepository;

  /// _buyListRepository: 買い物リストリポジトリのキャッシュインスタンス
  BuyListRepository? _buyListRepository;

  /// _buyPredictionRepository: 買い物予報リポジトリのキャッシュインスタンス
  BuyPredictionRepository? _buyPredictionRepository;

  /// _categoryRepository: カテゴリリポジトリのキャッシュインスタンス
  CategoryRepository? _categoryRepository;

  /// _itemTypeRepository: 品種リポジトリのキャッシュインスタンス
  ItemTypeRepository? _itemTypeRepository;

  /// _adConfigRepository: 広告設定リポジトリのキャッシュインスタンス
  AdConfigRepository? _adConfigRepository;

  /// _settingsRepository: ローカル設定リポジトリのキャッシュインスタンス
  SettingsRepository? _settingsRepository;

  /// @brief 在庫リポジトリを取得する（未生成の場合は生成してキャッシュする）
  /// @return InventoryRepository インスタンス
  InventoryRepository get inventoryRepository =>
      _inventoryRepository ??= InventoryRepositoryImpl();

  /// @brief 価格リポジトリを取得する（未生成の場合は生成してキャッシュする）
  /// @return PriceRepository インスタンス
  PriceRepository get priceRepository =>
      _priceRepository ??= PriceRepositoryImpl();

  /// @brief 買い物リストリポジトリを取得する（未生成の場合は生成してキャッシュする）
  /// @return BuyListRepository インスタンス
  BuyListRepository get buyListRepository =>
      _buyListRepository ??= BuyListRepositoryImpl();

  /// @brief 買い物予報リポジトリを取得する（未生成の場合は生成してキャッシュする）
  /// @return BuyPredictionRepository インスタンス
  BuyPredictionRepository get buyPredictionRepository =>
      _buyPredictionRepository ??= BuyPredictionRepositoryImpl();

  /// @brief カテゴリリポジトリを取得する（未生成の場合は生成してキャッシュする）
  /// @return CategoryRepository インスタンス
  CategoryRepository get categoryRepository =>
      _categoryRepository ??= CategoryRepositoryImpl();

  /// @brief 品種リポジトリを取得する（未生成の場合は生成してキャッシュする）
  /// @return ItemTypeRepository インスタンス
  ItemTypeRepository get itemTypeRepository =>
      _itemTypeRepository ??= ItemTypeRepositoryImpl();

  /// @brief 広告設定リポジトリを取得する（未生成の場合は生成してキャッシュする）
  /// @return AdConfigRepository インスタンス
  AdConfigRepository get adConfigRepository =>
      _adConfigRepository ??= AdConfigRepositoryImpl();

  /// @brief ローカル設定リポジトリを取得する（未生成の場合は生成してキャッシュする）
  /// @return SettingsRepository インスタンス
  SettingsRepository get settingsRepository =>
      _settingsRepository ??= SettingsRepositoryImpl();

  /// @brief テスト用に各リポジトリの実装をモック等へ差し替える
  /// @param inventoryRepository 差し替える在庫リポジトリ
  /// @param priceRepository 差し替える価格リポジトリ
  /// @param buyListRepository 差し替える買い物リストリポジトリ
  /// @param buyPredictionRepository 差し替える買い物予報リポジトリ
  /// @param categoryRepository 差し替えるカテゴリリポジトリ
  /// @param itemTypeRepository 差し替える品種リポジトリ
  /// @param adConfigRepository 差し替える広告設定リポジトリ
  /// @param settingsRepository 差し替えるローカル設定リポジトリ
  void configureForTest({
    InventoryRepository? inventoryRepository,
    PriceRepository? priceRepository,
    BuyListRepository? buyListRepository,
    BuyPredictionRepository? buyPredictionRepository,
    CategoryRepository? categoryRepository,
    ItemTypeRepository? itemTypeRepository,
    AdConfigRepository? adConfigRepository,
    SettingsRepository? settingsRepository,
  }) {
    if (inventoryRepository != null) _inventoryRepository = inventoryRepository;
    if (priceRepository != null) _priceRepository = priceRepository;
    if (buyListRepository != null) _buyListRepository = buyListRepository;
    if (buyPredictionRepository != null) {
      _buyPredictionRepository = buyPredictionRepository;
    }
    if (categoryRepository != null) _categoryRepository = categoryRepository;
    if (itemTypeRepository != null) _itemTypeRepository = itemTypeRepository;
    if (adConfigRepository != null) _adConfigRepository = adConfigRepository;
    if (settingsRepository != null) _settingsRepository = settingsRepository;
  }

  /// @brief テスト用にキャッシュされた各リポジトリインスタンスをリセットする
  void resetForTest() {
    _inventoryRepository = null;
    _priceRepository = null;
    _buyListRepository = null;
    _buyPredictionRepository = null;
    _categoryRepository = null;
    _itemTypeRepository = null;
    _adConfigRepository = null;
    _settingsRepository = null;
  }
}
