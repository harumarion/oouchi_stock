import 'package:oouchi_stock/domain/entities/buy_item.dart';
import 'package:oouchi_stock/domain/repositories/buy_prediction_repository.dart';

/// @brief 買い物予報リストアイテム削除ユースケース
///
/// 買い物予報画面での削除やリスト移動操作時に、対象アイテムを予報リストから削除する責務を持つ
class RemovePredictionItem {
  /// repository: 買い物予報リストデータの操作先リポジトリ
  final BuyPredictionRepository repository;

  /// @brief コンストラクタ
  /// @param repository 買い物予報リポジトリ
  RemovePredictionItem(this.repository);

  /// @brief 買い物予報リストから指定アイテムを削除する（削除・購入リスト移動操作時）
  /// @param item 削除対象の買い物予報アイテム
  Future<void> call(BuyItem item) => repository.removeItem(item);
}
