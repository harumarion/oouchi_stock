import 'package:oouchi_stock/domain/entities/price_info.dart';
import 'package:oouchi_stock/domain/usecases/delete_price_info.dart';
import 'package:oouchi_stock/domain/usecases/watch_price_by_type.dart';
import 'package:oouchi_stock/core/di/dependency_factory.dart';

/// セール情報履歴画面の状態を管理する ViewModel
class PriceHistoryViewModel {
  final String category;
  final String itemType;
  final WatchPriceByType watch;
  final DeletePriceInfo deleter;

  PriceHistoryViewModel({
    required this.category,
    required this.itemType,
    WatchPriceByType? watch,
    DeletePriceInfo? deleter,
    DependencyFactory? factory,
  })  : watch = watch ??
            (factory ?? DependencyFactory.instance).createWatchPriceByType(),
        deleter = deleter ??
            (factory ?? DependencyFactory.instance).createDeletePriceInfo();

  /// セール情報ストリーム
  Stream<List<PriceInfo>> stream() => watch(category, itemType);

  /// 指定 ID を削除
  Future<void> delete(String id) => deleter(id);
}
