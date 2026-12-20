import 'package:oouchi_stock/domain/repositories/price_repository.dart';

/// @brief セール情報削除ユースケース
///
/// 指定されたIDのセール・価格情報をリポジトリから削除する責務を持つ
class DeletePriceInfo {
  /// repository: 価格情報削除に利用するリポジトリ
  final PriceRepository repository;

  /// @brief コンストラクタ
  /// @param repository 価格情報リポジトリ
  DeletePriceInfo(this.repository);

  /// @brief 指定したIDのセール情報を削除する（セール情報削除操作時）
  /// @param id 削除対象の価格情報ID
  Future<void> call(String id) async {
    await repository.deletePriceInfo(id);
  }
}
