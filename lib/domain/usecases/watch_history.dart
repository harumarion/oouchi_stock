import 'package:oouchi_stock/domain/entities/history_entry.dart';
import 'package:oouchi_stock/domain/repositories/inventory_repository.dart';

/// @brief 在庫履歴監視ユースケース
///
/// 在庫詳細画面や履歴画面で、対象在庫の入出庫・棚卸し履歴をリアルタイムに監視する責務を持つ
class WatchHistory {
  /// repository: 在庫履歴データの取得元リポジトリ
  final InventoryRepository repository;

  /// @brief コンストラクタ
  /// @param repository 在庫リポジトリ
  WatchHistory(this.repository);

  /// @brief 指定した在庫IDの履歴一覧をストリームで監視する（在庫詳細・履歴画面表示時）
  /// @param inventoryId 監視対象の在庫ID
  /// @return 在庫履歴エントリ一覧のストリーム
  Stream<List<HistoryEntry>> call(String inventoryId) {
    return repository.watchHistory(inventoryId);
  }
}
