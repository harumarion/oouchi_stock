import 'package:oouchi_stock/domain/entities/buy_item.dart';
import 'package:oouchi_stock/domain/repositories/buy_list_repository.dart';

/// @brief 買い物リストアイテム追加ユースケース
///
/// 買い物リスト画面や自動追加処理から指定されたアイテムを買い物リストへ登録する責務を持つ
class AddBuyItem {
  /// repository: 買い物リストデータの保存先リポジトリ
  final BuyListRepository repository;

  /// @brief コンストラクタ
  /// @param repository 買い物リストリポジトリ
  AddBuyItem(this.repository);

  /// @brief 買い物リストにアイテムを追加する（手動追加・自動追加時）
  /// @param item 追加対象の買い物アイテム
  Future<void> call(BuyItem item) => repository.addItem(item);
}
