import 'package:oouchi_stock/domain/repositories/inventory_repository.dart';

/// @brief 在庫削除ユースケース
///
/// 指定された在庫IDの在庫データをリポジトリから削除する責務を持つ
class DeleteInventory {
  /// repository: 在庫データ削除に利用するリポジトリ
  final InventoryRepository repository;

  /// @brief コンストラクタ
  /// @param repository 在庫リポジトリ
  DeleteInventory(this.repository);

  /// @brief 指定したIDの在庫を削除する（在庫削除操作時）
  /// @param id 削除対象の在庫ID
  Future<void> call(String id) async {
    await repository.deleteInventory(id);
  }
}
