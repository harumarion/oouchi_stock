import 'package:oouchi_stock/domain/entities/category.dart';
import 'package:oouchi_stock/domain/entities/category_order.dart';
import 'package:oouchi_stock/domain/repositories/category_repository.dart';
import 'package:oouchi_stock/domain/repositories/settings_repository.dart';

/// カテゴリ一覧を並び順設定を適用して監視するユースケース
class WatchCategories {
  final CategoryRepository _categoryRepository;
  final SettingsRepository _settingsRepository;

  WatchCategories(this._categoryRepository, this._settingsRepository);

  /// 並び順を適用したカテゴリ一覧のストリームを返す
  Stream<List<Category>> call() {
    return _categoryRepository.watchCategories().asyncMap((list) async {
      final order = await _settingsRepository.loadCategoryOrder();
      return sortCategoriesByOrder(list, order);
    });
  }

  /// 初期カテゴリリストに並び順を適用して返す
  Future<List<Category>> applyOrder(List<Category> list) async {
    final order = await _settingsRepository.loadCategoryOrder();
    return sortCategoriesByOrder(list, order);
  }
}
