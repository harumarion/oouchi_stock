import 'package:oouchi_stock/domain/repositories/inventory_repository.dart';
import 'package:oouchi_stock/domain/repositories/price_repository.dart';
import 'package:oouchi_stock/domain/repositories/buy_list_repository.dart';
import 'package:oouchi_stock/domain/repositories/buy_prediction_repository.dart';

/// @brief 在庫と関連データの一括削除ユースケース
///
/// 在庫削除時に紐づくセール情報・買い物リスト・買い物予報リストのデータも整合性を保って削除する責務を持つ
class DeleteInventoryWithRelations {
  /// _inventory: 在庫データを操作するリポジトリ
  final InventoryRepository _inventory;

  /// _price: 価格情報を操作するリポジトリ
  final PriceRepository _price;

  /// _buy: 買い物リストを操作するリポジトリ
  final BuyListRepository _buy;

  /// _prediction: 買い物予報リストを操作するリポジトリ
  final BuyPredictionRepository _prediction;

  /// @brief コンストラクタ
  /// @param _inventory 在庫リポジトリ
  /// @param _price 価格情報リポジトリ
  /// @param _buy 買い物リストリポジトリ
  /// @param _prediction 買い物予報リポジトリ
  DeleteInventoryWithRelations(
    this._inventory,
    this._price,
    this._buy,
    this._prediction,
  );

  /// @brief 在庫とそれに関連するすべてのデータを削除する（在庫詳細画面や一覧画面での削除操作時）
  /// @param id 削除対象の在庫ID
  Future<void> call(String id) async {
    await _price.deleteByInventoryId(id);
    await _buy.removeItemsByInventoryId(id);
    await _prediction.removeItemsByInventoryId(id);
    await _inventory.deleteInventory(id);
  }
}
