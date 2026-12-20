import 'package:oouchi_stock/domain/entities/inventory.dart';
import 'package:oouchi_stock/domain/repositories/inventory_repository.dart';

/// @brief 低在庫監視ユースケース
///
/// 残量が指定したしきい値以下の在庫を監視し、補充が必要な商品を抽出する責務を持つ
class WatchLowInventory {
  /// repository: 在庫データの取得元リポジトリ
  final InventoryRepository repository;

  /// @brief コンストラクタ
  /// @param repository 在庫リポジトリ
  WatchLowInventory(this.repository);

  /// @brief 残量がしきい値以下の在庫一覧をストリームで監視する（買い物リスト・予報表示時）
  /// @param threshold 補充が必要と判定する在庫数のしきい値
  /// @return しきい値以下の在庫一覧のストリーム
  Stream<List<Inventory>> call(double threshold) {
    return repository.watchNeedsBuy(threshold);
  }
}
