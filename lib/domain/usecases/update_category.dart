import 'package:oouchi_stock/domain/entities/category.dart';
import 'package:oouchi_stock/domain/repositories/category_repository.dart';

/// @brief カテゴリ更新ユースケース
///
/// カテゴリ編集画面などで変更されたカテゴリ情報をリポジトリへ反映する責務を持つ
class UpdateCategory {
  /// repository: カテゴリデータの更新に利用するリポジトリ
  final CategoryRepository repository;

  /// @brief コンストラクタ
  /// @param repository カテゴリリポジトリ
  UpdateCategory(this.repository);

  /// @brief カテゴリ情報を更新する（カテゴリ編集の保存操作時）
  /// @param category 更新後のカテゴリエンティティ
  Future<void> call(Category category) async {
    await repository.updateCategory(category);
  }
}
