import 'package:oouchi_stock/domain/entities/buy_item.dart';
import 'package:oouchi_stock/domain/repositories/buy_prediction_repository.dart';

/// @brief 買い物予報リスト監視ユースケース
///
/// 買い物予報画面の表示時に、買い物予報リストの変更をリアルタイムで監視する責務を持つ
class WatchPredictionItems {
  /// repository: 買い物予報リストデータの取得元リポジトリ
  final BuyPredictionRepository repository;

  /// @brief コンストラクタ
  /// @param repository 買い物予報リポジトリ
  WatchPredictionItems(this.repository);

  /// @brief 買い物予報リストの変更をストリームで取得する（買い物予報画面表示時）
  /// @return 買い物予報アイテム一覧のストリーム
  Stream<List<BuyItem>> call() => repository.watchItems();
}
