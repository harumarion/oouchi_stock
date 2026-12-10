import 'package:oouchi_stock/domain/repositories/inventory_repository.dart';

/// @brief 棚卸し実行ユースケース
///
/// 棚卸し操作時に変更前後の数量および差分を記録し、在庫数量を更新する責務を持つ
class Stocktake {
  /// repository: 在庫更新および棚卸し履歴保存に利用するリポジトリ
  final InventoryRepository repository;

  /// @brief コンストラクタ
  /// @param repository 在庫リポジトリ
  Stocktake(this.repository);

  /// @brief 指定した在庫の棚卸しを実行する（棚卸し画面・ダイアログでの確定操作時）
  /// @param id 対象の在庫ID
  /// @param before 棚卸し前の数量
  /// @param after 棚卸し後の実在庫数量
  /// @param diff 変更前後の差分数量
  Future<void> call(
      String id, double before, double after, double diff) async {
    await repository.stocktake(id, before, after, diff);
  }
}
