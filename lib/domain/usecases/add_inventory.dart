import 'package:oouchi_stock/domain/entities/inventory.dart';
import 'package:oouchi_stock/domain/repositories/inventory_repository.dart';

/// @brief 在庫追加ユースケース
///
/// 在庫登録画面で入力された在庫情報をリポジトリへ新規登録する責務を持つ
class AddInventory {
  /// repository: 在庫データの保存先リポジトリ
  final InventoryRepository repository;

  /// @brief コンストラクタ
  /// @param repository 在庫リポジトリ
  AddInventory(this.repository);

  /// @brief 在庫を新規登録する（在庫登録画面での保存操作時）
  /// @param inventory 登録する在庫エンティティ
  Future<void> call(Inventory inventory) async {
    await repository.addInventory(inventory);
  }
}
