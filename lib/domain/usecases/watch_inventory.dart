import 'package:oouchi_stock/domain/entities/inventory.dart';
import 'package:oouchi_stock/domain/repositories/inventory_repository.dart';

/// @brief 単一在庫監視ユースケース
///
/// 在庫詳細画面の表示時に、指定された在庫IDの最新状態をリアルタイムで監視する責務を持つ
class WatchInventory {
  /// repository: 在庫データの取得元リポジトリ
  final InventoryRepository repository;

  /// @brief コンストラクタ
  /// @param repository 在庫リポジトリ
  WatchInventory(this.repository);

  /// @brief 指定した在庫IDの在庫データをストリームで監視する（在庫詳細画面表示時）
  /// @param id 監視対象の在庫ID
  /// @return 対象在庫エンティティのストリーム（存在しない場合は null）
  Stream<Inventory?> call(String id) {
    return repository.watchInventory(id);
  }
}
