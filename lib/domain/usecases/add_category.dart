import 'package:oouchi_stock/domain/entities/category.dart';
import 'package:oouchi_stock/domain/repositories/category_repository.dart';

/// @brief カテゴリ追加ユースケース
///
/// カテゴリ管理画面などで新しいカテゴリを永続化するためのユースケース
class AddCategory {
  /// repository: カテゴリデータの保存先リポジトリ
  final CategoryRepository repository;

  /// @brief コンストラクタ
  /// @param repository カテゴリリポジトリ
  AddCategory(this.repository);

  /// @brief カテゴリを新規保存する（カテゴリ追加操作時）
  /// @param category 追加するカテゴリエンティティ
  Future<void> call(Category category) async {
    await repository.addCategory(category);
  }
}
