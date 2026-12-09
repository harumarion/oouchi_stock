import 'package:oouchi_stock/domain/entities/category.dart';

/// カテゴリデータを扱うリポジトリ
abstract class CategoryRepository {
  /// カテゴリ一覧をリアルタイム監視する
  Stream<List<Category>> watchCategories();

  /// カテゴリ一覧を1回取得する
  Future<List<Category>> fetchCategories();

  /// カテゴリを追加してIDを返す
  Future<String> addCategory(Category category);

  /// 既存カテゴリを更新する
  Future<void> updateCategory(Category category);

  /// 指定IDのカテゴリを削除する
  Future<void> deleteCategory(int categoryId);
}
