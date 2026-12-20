import 'package:oouchi_stock/domain/entities/item_type.dart';
import 'package:oouchi_stock/domain/repositories/item_type_repository.dart';

/// @brief 品種追加ユースケース
///
/// 品種管理画面などで新しい品種データをリポジトリに保存する責務を持つ
class AddItemType {
  /// repository: 品種データの保存先リポジトリ
  final ItemTypeRepository repository;

  /// @brief コンストラクタ
  /// @param repository 品種リポジトリ
  AddItemType(this.repository);

  /// @brief 品種を新規保存する（品種追加操作時）
  /// @param itemType 追加する品種エンティティ
  Future<void> call(ItemType itemType) async {
    await repository.addItemType(itemType);
  }
}
