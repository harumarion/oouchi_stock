import 'package:oouchi_stock/domain/entities/item_type.dart';
import 'package:oouchi_stock/domain/repositories/item_type_repository.dart';

/// @brief 品種一覧監視ユースケース
///
/// 品種選択や品種管理画面で、登録されている品種一覧の変更をリアルタイムに監視する責務を持つ
class WatchItemTypes {
  /// _repository: 品種一覧の取得元リポジトリ
  final ItemTypeRepository _repository;

  /// @brief コンストラクタ
  /// @param _repository 品種リポジトリ
  WatchItemTypes(this._repository);

  /// @brief 品種一覧のストリームを返す（画面初期表示・変更監視時）
  /// @return 品種エンティティ一覧のストリーム
  Stream<List<ItemType>> call() => _repository.watchItemTypes();
}
