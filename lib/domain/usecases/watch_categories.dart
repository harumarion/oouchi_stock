import 'package:oouchi_stock/domain/entities/category.dart';
import 'package:oouchi_stock/domain/entities/category_order.dart';
import 'package:oouchi_stock/domain/repositories/category_repository.dart';
import 'package:oouchi_stock/domain/repositories/settings_repository.dart';

/// @brief カテゴリ一覧監視ユースケース
///
/// 在庫一覧やカテゴリ管理画面向けに、保存された並び順設定を適用しながらカテゴリ一覧を監視する責務を持つ
class WatchCategories {
  /// _categoryRepository: カテゴリ一覧の取得元リポジトリ
  final CategoryRepository _categoryRepository;

  /// _settingsRepository: カテゴリの並び順設定を取得するリポジトリ
  final SettingsRepository _settingsRepository;

  /// @brief コンストラクタ
  /// @param _categoryRepository カテゴリリポジトリ
  /// @param _settingsRepository 設定リポジトリ
  WatchCategories(this._categoryRepository, this._settingsRepository);

  /// @brief 並び順を適用したカテゴリ一覧のストリームを返す（画面初期表示・更新監視時）
  /// @return 並び替え済みカテゴリ一覧のストリーム
  Stream<List<Category>> call() {
    return _categoryRepository.watchCategories().asyncMap((list) async {
      final order = await _settingsRepository.loadCategoryOrder();
      return sortCategoriesByOrder(list, order);
    });
  }

  /// @brief 初期カテゴリリストに並び順設定を適用して返す（初期データ整形時）
  /// @param list 並び替え対象のカテゴリリスト
  /// @return 並び替え済みのカテゴリリスト
  Future<List<Category>> applyOrder(List<Category> list) async {
    final order = await _settingsRepository.loadCategoryOrder();
    return sortCategoriesByOrder(list, order);
  }
}
