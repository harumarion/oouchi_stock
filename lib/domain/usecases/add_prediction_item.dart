import 'package:oouchi_stock/domain/entities/buy_item.dart';
import 'package:oouchi_stock/domain/repositories/buy_prediction_repository.dart';

/// @brief 買い物予報アイテム追加ユースケース
///
/// 買い物予報画面や自動判定処理から指定されたアイテムを買い物予報リストへ追加する責務を持つ
class AddPredictionItem {
  /// repository: 買い物予報リストデータの保存先リポジトリ
  final BuyPredictionRepository repository;

  /// @brief コンストラクタ
  /// @param repository 買い物予報リポジトリ
  AddPredictionItem(this.repository);

  /// @brief 買い物予報リストにアイテムを追加する（手動追加・自動追加時）
  /// @param item 追加対象の買い物予報アイテム
  Future<void> call(BuyItem item) => repository.addItem(item);
}
