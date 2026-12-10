import 'package:oouchi_stock/domain/entities/buy_item.dart';

/// @brief BuyListRepository: 買い物リストを操作するリポジトリインターフェース
///
/// 買い物リストの監視・追加・削除および手動削除済み在庫ID（無視リスト）の管理を担当する。
abstract class BuyListRepository {
  /// @brief 買い物リストの変更を監視する
  /// @return 買い物アイテム一覧を流すストリーム
  Stream<List<BuyItem>> watchItems();

  /// @brief 買い物リストにアイテムを追加する
  /// @param item 追加対象の買い物アイテム
  Future<void> addItem(BuyItem item);

  /// @brief 買い物リストからアイテムを削除する
  /// @param item 削除対象の買い物アイテム
  Future<void> removeItem(BuyItem item);

  /// @brief 手動削除した在庫IDを無視リストに保存する
  /// @param id 無視対象として記録する在庫ID
  Future<void> addIgnoredId(String id);

  /// @brief 指定した在庫IDの手動削除状態（無視リスト）を解除する
  /// @param id 無視リストから削除する在庫ID
  Future<void> removeIgnoredId(String id);

  /// @brief 保存された削除済み在庫ID一覧を取得する
  /// @return 無視リストに登録されている在庫IDのリスト
  Future<List<String>> loadIgnoredIds();

  /// @brief 在庫IDに紐づく買い物リストアイテムをすべて削除する
  /// @param inventoryId 削除対象となる紐づけ在庫ID
  Future<void> removeItemsByInventoryId(String inventoryId);
}
