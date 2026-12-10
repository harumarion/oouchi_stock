import 'package:oouchi_stock/domain/entities/item_type.dart';
import 'package:oouchi_stock/domain/repositories/item_type_repository.dart';

/// @brief 品種更新ユースケース
///
/// 品種編集画面などで変更された品種データをリポジトリへ反映する責務を持つ
class UpdateItemType {
  /// repository: 品種データの更新に利用するリポジトリ
  final ItemTypeRepository repository;

  /// @brief コンストラクタ
  /// @param repository 品種リポジトリ
  UpdateItemType(this.repository);

  /// @brief 品種情報を更新する（品種編集の保存操作時）
  /// @param itemType 更新後の品種エンティティ
  Future<void> call(ItemType itemType) async {
    await repository.updateItemType(itemType);
  }
}
