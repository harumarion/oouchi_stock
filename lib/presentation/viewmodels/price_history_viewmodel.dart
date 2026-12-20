import 'package:oouchi_stock/domain/entities/price_info.dart';
import 'package:oouchi_stock/domain/usecases/delete_price_info.dart';
import 'package:oouchi_stock/domain/usecases/watch_price_by_type.dart';
import 'package:oouchi_stock/core/di/dependency_factory.dart';

/// @brief セール情報履歴画面（PriceHistoryPage）の状態を管理する ViewModel
///
/// 指定されたカテゴリ・品種のセール価格履歴の監視および削除処理を担当する。
class PriceHistoryViewModel {
  /// category: 履歴を表示する対象カテゴリ名
  final String category;

  /// itemType: 履歴を表示する対象品種名
  final String itemType;

  /// watch: 品種別セール情報監視ユースケース
  final WatchPriceByType watch;

  /// deleter: セール情報削除ユースケース
  final DeletePriceInfo deleter;

  /// @brief セール情報履歴画面用の ViewModel を生成する
  /// @param category 対象のカテゴリ名
  /// @param itemType 対象の品種名
  /// @param watch 差し替え用の品種別セール情報監視ユースケース
  /// @param deleter 差し替え用のセール情報削除ユースケース
  /// @param factory テスト時などに差し替え可能な DI ファクトリ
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

  /// @brief 対象カテゴリ・品種のセール情報履歴をリアルタイム監視するストリームを取得する
  /// @return セール情報一覧のストリーム
  Stream<List<PriceInfo>> stream() => watch(category, itemType);

  /// @brief セール情報履歴画面で削除操作を行った際に指定されたセール情報を削除する
  /// @param id 削除対象のセール情報 ID
  /// @return 非同期処理の完了を表す Future
  Future<void> delete(String id) => deleter(id);
}
