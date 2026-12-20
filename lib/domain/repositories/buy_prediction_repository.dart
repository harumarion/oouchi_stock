import 'package:oouchi_stock/domain/entities/buy_item.dart';

/// @brief BuyPredictionRepository: 買い物予報リストを操作するリポジトリインターフェース
///
/// 買い物予報アイテムの監視・追加・削除および在庫ID単位での一括削除を担当する。
abstract class BuyPredictionRepository {
  /// @brief 予報リストの変更を監視する
  /// @return 買い物予報アイテム一覧を流すストリーム
  Stream<List<BuyItem>> watchItems();

  /// @brief 予報リストにアイテムを追加する
  /// @param item 追加対象の買い物予報アイテム
  Future<void> addItem(BuyItem item);

  /// @brief 予報リストからアイテムを削除する
  /// @param item 削除対象の買い物予報アイテム
  Future<void> removeItem(BuyItem item);

  /// @brief 在庫IDに紐づく予報アイテムをすべて削除する
  /// @param inventoryId 削除対象となる紐づけ在庫ID
  Future<void> removeItemsByInventoryId(String inventoryId);
}
