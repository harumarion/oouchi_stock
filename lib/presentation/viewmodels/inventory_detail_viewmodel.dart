import 'package:oouchi_stock/domain/repositories/inventory_repository.dart';
import 'package:oouchi_stock/domain/entities/inventory.dart';
import 'package:oouchi_stock/domain/entities/history_entry.dart';
import 'package:oouchi_stock/core/di/dependency_factory.dart';

/// @brief 在庫詳細画面（InventoryDetailPage）の状態を管理する ViewModel
///
/// 指定された在庫の最新情報および数量変更履歴の監視ストリームを提供する。
class InventoryDetailViewModel {
  /// inventoryId: 表示対象の在庫 ID
  final String inventoryId;

  /// repository: 在庫および履歴データを取得するリポジトリ
  final InventoryRepository repository;

  /// @brief 在庫詳細画面用の ViewModel を生成する
  /// @param inventoryId 表示対象の在庫 ID
  /// @param repository テスト時などに差し替え可能な在庫リポジトリ
  InventoryDetailViewModel({required this.inventoryId, InventoryRepository? repository})
      : repository =
            repository ?? DependencyFactory.instance.inventoryRepository;

  /// @brief 対象在庫の詳細情報をリアルタイム監視するストリームを取得する
  /// @return 在庫エンティティ（存在しない場合は null）のストリーム
  Stream<Inventory?> inventoryStream() => repository.watchInventory(inventoryId);

  /// @brief 対象在庫の履歴一覧をリアルタイム監視するストリームを取得する
  /// @return 履歴エントリ一覧のストリーム
  Stream<List<HistoryEntry>> historyStream() => repository.watchHistory(inventoryId);
}
