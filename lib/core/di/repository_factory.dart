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

/// リポジトリをまとめて生成・キャッシュするコンポジションルート用ファクトリ
class RepositoryFactory {
  RepositoryFactory._internal();

  /// シングルトンインスタンス
  static final RepositoryFactory instance = RepositoryFactory._internal();

  InventoryRepository? _inventoryRepository;
  PriceRepository? _priceRepository;
  BuyListRepository? _buyListRepository;
  BuyPredictionRepository? _buyPredictionRepository;
  CategoryRepository? _categoryRepository;
  ItemTypeRepository? _itemTypeRepository;
  AdConfigRepository? _adConfigRepository;
  SettingsRepository? _settingsRepository;

  /// 在庫リポジトリ
  InventoryRepository get inventoryRepository =>
      _inventoryRepository ??= InventoryRepositoryImpl();

  /// 価格リポジトリ
  PriceRepository get priceRepository =>
      _priceRepository ??= PriceRepositoryImpl();

  /// 買い物リストリポジトリ
  BuyListRepository get buyListRepository =>
      _buyListRepository ??= BuyListRepositoryImpl();

  /// 買い物予報リポジトリ
  BuyPredictionRepository get buyPredictionRepository =>
      _buyPredictionRepository ??= BuyPredictionRepositoryImpl();

  /// カテゴリリポジトリ
  CategoryRepository get categoryRepository =>
      _categoryRepository ??= CategoryRepositoryImpl();

  /// 品種リポジトリ
  ItemTypeRepository get itemTypeRepository =>
      _itemTypeRepository ??= ItemTypeRepositoryImpl();

  /// 広告設定リポジトリ
  AdConfigRepository get adConfigRepository =>
      _adConfigRepository ??= AdConfigRepositoryImpl();

  /// ローカル設定リポジトリ
  SettingsRepository get settingsRepository =>
      _settingsRepository ??= SettingsRepositoryImpl();

  /// テスト用に各リポジトリを差し替える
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

  /// テスト用にリポジトリのキャッシュをリセットする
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
