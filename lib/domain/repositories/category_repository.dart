import 'package:oouchi_stock/domain/entities/category.dart';

/// @brief CategoryRepository: カテゴリデータを扱うリポジトリインターフェース
///
/// 商品カテゴリのリアルタイム監視・取得・追加・更新・削除を担当する。
abstract class CategoryRepository {
  /// @brief カテゴリ一覧をリアルタイム監視する
  /// @return カテゴリ一覧を流すストリーム
  Stream<List<Category>> watchCategories();

  /// @brief カテゴリ一覧を1回取得する
  /// @return 取得したカテゴリ一覧
  Future<List<Category>> fetchCategories();

  /// @brief カテゴリを追加して生成されたIDを返す
  /// @param category 追加するカテゴリ情報
  /// @return 登録されたカテゴリのID文字列
  Future<String> addCategory(Category category);

  /// @brief 既存カテゴリを更新する
  /// @param category 更新後のカテゴリ情報
  Future<void> updateCategory(Category category);

  /// @brief 指定IDのカテゴリを削除する
  /// @param categoryId 削除対象のカテゴリID
  Future<void> deleteCategory(int categoryId);
}
