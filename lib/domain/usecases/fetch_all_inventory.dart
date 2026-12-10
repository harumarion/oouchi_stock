import 'package:oouchi_stock/domain/entities/inventory.dart';
import 'package:oouchi_stock/domain/repositories/inventory_repository.dart';

/// @brief 全在庫取得ユースケース
///
/// リポジトリに保存されているすべての在庫データを一括取得する責務を持つ
class FetchAllInventory {
  /// repository: 在庫取得に利用するリポジトリ
  final InventoryRepository repository;

  /// @brief コンストラクタ
  /// @param repository 在庫リポジトリ
  FetchAllInventory(this.repository);

  /// @brief 登録されているすべての在庫一覧を取得する（初期読み込み・一括処理時）
  /// @return 全在庫エンティティのリスト
  Future<List<Inventory>> call() {
    return repository.fetchAll();
  }
}
