import 'package:oouchi_stock/domain/entities/item_type.dart';
import 'package:oouchi_stock/domain/repositories/item_type_repository.dart';

/// 品種一覧を監視するユースケース
class WatchItemTypes {
  final ItemTypeRepository _repository;

  WatchItemTypes(this._repository);

  /// 品種一覧のストリームを返す
  Stream<List<ItemType>> call() => _repository.watchItemTypes();
}
