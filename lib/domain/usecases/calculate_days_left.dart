import 'package:oouchi_stock/domain/entities/inventory.dart';
import 'package:oouchi_stock/domain/repositories/inventory_repository.dart';

/// @brief 在庫残量から残り日数を計算するユースケース
///
/// 在庫の総容量と月間消費量から、在庫がなくなるまでの予測日数を算出する責務を持つ
class CalculateDaysLeft {
  /// repository: 在庫データ取得用リポジトリ
  final InventoryRepository repository;

  /// @brief コンストラクタ
  /// @param repository 在庫リポジトリ
  CalculateDaysLeft(this.repository);

  /// @brief 指定した在庫の残量がなくなるまでの日数を計算する（在庫詳細画面などの表示時）
  /// @param inventory 計算対象の在庫エンティティ
  /// @return 残り日数（月間消費量が0以下の場合は9999）
  Future<int> call(Inventory inventory) async {
    if (inventory.monthlyConsumption <= 0) return 9999;
    final days =
        (inventory.totalVolume / inventory.monthlyConsumption * 30).ceil();
    return days;
  }
}
