import 'package:oouchi_stock/domain/entities/price_info.dart';
import 'package:oouchi_stock/domain/repositories/price_repository.dart';

/// @brief カテゴリ別セール情報監視ユースケース
///
/// セール情報画面や在庫一覧画面で、指定カテゴリのセール情報をリアルタイムに監視する責務を持つ
class WatchPriceByCategory {
  /// repository: セール情報の取得元リポジトリ
  final PriceRepository repository;

  /// @brief コンストラクタ
  /// @param repository 価格情報リポジトリ
  WatchPriceByCategory(this.repository);

  /// @brief 指定カテゴリのセール情報一覧をストリームで監視する（セール一覧画面表示・タブ切替時）
  /// @param category 監視対象のカテゴリ名
  /// @return 指定カテゴリの価格情報一覧のストリーム
  Stream<List<PriceInfo>> call(String category) {
    return repository.watchByCategory(category);
  }
}
