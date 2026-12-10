import 'package:oouchi_stock/domain/entities/inventory.dart';
import 'package:oouchi_stock/domain/entities/history_entry.dart';

/// @brief InventoryRepository: 在庫データを操作するリポジトリインターフェース
///
/// 在庫の監視・取得・追加・更新・削除・数量増減・棚卸し記録・履歴監視を担当する。
abstract class InventoryRepository {
  /// @brief カテゴリごとの在庫一覧を監視する
  /// @param category 監視対象のカテゴリ名
  /// @return 該当カテゴリの在庫一覧を流すストリーム
  Stream<List<Inventory>> watchByCategory(String category);

  /// @brief 全在庫を取得する
  /// @return 登録されている全在庫情報のリスト
  Future<List<Inventory>> fetchAll();

  /// @brief 在庫を追加して生成されたIDを返す
  /// @param inventory 追加する在庫情報
  /// @return 登録された在庫ドキュメントID
  Future<String> addInventory(Inventory inventory);

  /// @brief 在庫の数量を増減させる
  /// @param id 対象の在庫ドキュメントID
  /// @param amount 増減させる量
  /// @param type 操作種別（add/used など）
  Future<void> updateQuantity(String id, double amount, String type);

  /// @brief 在庫情報を更新する
  /// @param inventory 更新後の在庫情報
  Future<void> updateInventory(Inventory inventory);

  /// @brief 指定IDの在庫情報をストリームで取得する
  /// @param inventoryId 監視対象の在庫ドキュメントID
  /// @return 在庫情報（存在しない場合は null）を流すストリーム
  Stream<Inventory?> watchInventory(String inventoryId);

  /// @brief 在庫操作履歴を監視する
  /// @param inventoryId 履歴を監視する在庫ドキュメントID
  /// @return 在庫履歴レコード一覧を流すストリーム
  Stream<List<HistoryEntry>> watchHistory(String inventoryId);

  /// @brief 棚卸し結果を記録する
  /// @param id 対象の在庫ドキュメントID
  /// @param before 棚卸し前の総容量
  /// @param after 棚卸し後の総容量
  /// @param diff 増減差分
  Future<void> stocktake(
      String id, double before, double after, double diff);

  /// @brief 在庫を削除する
  /// @param id 削除対象の在庫ドキュメントID
  Future<void> deleteInventory(String id);

  /// @brief 残量が一定以下の在庫を監視する
  /// @param threshold 購入が必要と判定する残量しきい値
  /// @return しきい値以下の在庫一覧を流すストリーム
  Stream<List<Inventory>> watchNeedsBuy(double threshold);
}
