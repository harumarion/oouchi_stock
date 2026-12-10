import 'package:oouchi_stock/domain/entities/buy_item.dart';
import 'package:oouchi_stock/domain/repositories/buy_list_repository.dart';

/// @brief 買い物リストアイテム削除ユースケース
///
/// 買い物リスト画面での購入完了や削除操作時に、対象アイテムをリストから削除する責務を持つ
class RemoveBuyItem {
  /// repository: 買い物リストデータの操作先リポジトリ
  final BuyListRepository repository;

  /// @brief コンストラクタ
  /// @param repository 買い物リストリポジトリ
  RemoveBuyItem(this.repository);

  /// @brief 買い物リストから指定アイテムを削除する（購入チェック・削除操作時）
  /// @param item 削除対象の買い物アイテム
  Future<void> call(BuyItem item) => repository.removeItem(item);
}
