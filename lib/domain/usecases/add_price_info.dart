import 'package:oouchi_stock/domain/entities/price_info.dart';
import 'package:oouchi_stock/domain/repositories/price_repository.dart';

/// @brief セール情報追加ユースケース
///
/// セール情報登録画面などから価格・セール情報をリポジトリへ保存する責務を持つ
class AddPriceInfo {
  /// repository: セール情報の保存先リポジトリ
  final PriceRepository repository;

  /// @brief コンストラクタ
  /// @param repository 価格情報リポジトリ
  AddPriceInfo(this.repository);

  /// @brief セール情報を追加保存する（セール情報登録操作時）
  /// @param info 追加する価格情報エンティティ
  Future<void> call(PriceInfo info) async {
    await repository.addPriceInfo(info);
  }
}
