import 'package:oouchi_stock/domain/entities/price_info.dart';
import 'package:oouchi_stock/domain/repositories/price_repository.dart';

/// @brief カテゴリ・品種別セール情報監視ユースケース
///
/// セール情報画面や在庫詳細画面で、カテゴリと品種で絞り込んだセール情報をリアルタイムに監視する責務を持つ
class WatchPriceByType {
  /// repository: セール情報の取得元リポジトリ
  final PriceRepository repository;

  /// @brief コンストラクタ
  /// @param repository 価格情報リポジトリ
  WatchPriceByType(this.repository);

  /// @brief 指定カテゴリと品種のセール情報一覧をストリームで監視する（品種絞り込み・詳細画面表示時）
  /// @param category 監視対象のカテゴリ名
  /// @param type 監視対象の品種名
  /// @return 条件に合致する価格情報一覧のストリーム
  Stream<List<PriceInfo>> call(String category, String type) {
    return repository.watchByType(category, type);
  }
}
