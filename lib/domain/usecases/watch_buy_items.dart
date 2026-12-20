import 'package:oouchi_stock/domain/entities/buy_item.dart';
import 'package:oouchi_stock/domain/repositories/buy_list_repository.dart';

/// @brief 買い物リスト監視ユースケース
///
/// 買い物リスト画面の表示時に、買い物リストの変更をリアルタイムで監視する責務を持つ
class WatchBuyItems {
  /// repository: 買い物リストデータの取得元リポジトリ
  final BuyListRepository repository;

  /// @brief コンストラクタ
  /// @param repository 買い物リストリポジトリ
  WatchBuyItems(this.repository);

  /// @brief 買い物リストの変更をストリームで取得する（買い物リスト画面表示時）
  /// @return 買い物アイテム一覧のストリーム
  Stream<List<BuyItem>> call() => repository.watchItems();
}
