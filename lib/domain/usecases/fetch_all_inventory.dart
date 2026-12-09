import 'package:oouchi_stock/domain/entities/inventory.dart';
import 'package:oouchi_stock/domain/repositories/inventory_repository.dart';

/// すべての在庫を取得するユースケース

class FetchAllInventory {
  /// 在庫取得に利用するリポジトリ
  final InventoryRepository repository;

  FetchAllInventory(this.repository);

  Future<List<Inventory>> call() {
    return repository.fetchAll();
  }
}
