import 'package:oouchi_stock/domain/entities/inventory.dart';
import 'package:oouchi_stock/domain/repositories/inventory_repository.dart';

/// @brief カテゴリ別在庫一覧監視ユースケース
///
/// 在庫一覧画面のカテゴリタブ表示時に、指定カテゴリの在庫一覧をリアルタイムで監視する責務を持つ
class WatchInventories {
  /// repository: 在庫データの取得元リポジトリ
  final InventoryRepository repository;

  /// @brief コンストラクタ
  /// @param repository 在庫リポジトリ
  WatchInventories(this.repository);

  /// @brief 指定カテゴリの在庫一覧をストリームで監視する（在庫一覧画面表示・タブ切替時）
  /// @param category 監視対象のカテゴリ名
  /// @return 指定カテゴリに属する在庫一覧のストリーム
  Stream<List<Inventory>> call(String category) {
    return repository.watchByCategory(category);
  }
}
