import 'package:oouchi_stock/domain/entities/price_info.dart';
import 'package:oouchi_stock/domain/repositories/price_repository.dart';

/// @brief セール情報更新ユースケース
///
/// セール情報編集画面などで変更された価格・セール情報をリポジトリへ反映する責務を持つ
class UpdatePriceInfo {
  /// repository: 価格情報の更新に利用するリポジトリ
  final PriceRepository repository;

  /// @brief コンストラクタ
  /// @param repository 価格情報リポジトリ
  UpdatePriceInfo(this.repository);

  /// @brief セール情報を更新する（セール情報編集の保存操作時）
  /// @param info 更新後の価格情報エンティティ
  Future<void> call(PriceInfo info) async {
    await repository.updatePriceInfo(info);
  }
}
