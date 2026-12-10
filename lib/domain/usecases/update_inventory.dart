import 'package:oouchi_stock/domain/entities/inventory.dart';
import 'package:oouchi_stock/domain/repositories/inventory_repository.dart';

/// @brief 在庫情報更新ユースケース
///
/// 在庫編集画面などで変更された在庫エンティティの内容をリポジトリへ保存する責務を持つ
class UpdateInventory {
  /// repository: 在庫更新に利用するリポジトリ
  final InventoryRepository repository;

  /// @brief コンストラクタ
  /// @param repository 在庫リポジトリ
  UpdateInventory(this.repository);

  /// @brief 在庫情報を更新する（在庫編集画面での保存操作時）
  /// @param inventory 更新後の在庫エンティティ
  Future<void> call(Inventory inventory) async {
    await repository.updateInventory(inventory);
  }
}
