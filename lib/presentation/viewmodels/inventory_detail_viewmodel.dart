import 'package:oouchi_stock/domain/repositories/inventory_repository.dart';
import 'package:oouchi_stock/domain/entities/inventory.dart';
import 'package:oouchi_stock/domain/entities/history_entry.dart';
import 'package:oouchi_stock/core/di/dependency_factory.dart';

/// 在庫詳細画面の状態を管理する ViewModel
class InventoryDetailViewModel {
  final String inventoryId;
  final InventoryRepository repository;

  InventoryDetailViewModel({required this.inventoryId, InventoryRepository? repository})
      : repository =
            repository ?? DependencyFactory.instance.inventoryRepository;

  /// 在庫を監視するストリーム
  Stream<Inventory?> inventoryStream() => repository.watchInventory(inventoryId);

  /// 履歴を監視するストリーム
  Stream<List<HistoryEntry>> historyStream() => repository.watchHistory(inventoryId);
}
