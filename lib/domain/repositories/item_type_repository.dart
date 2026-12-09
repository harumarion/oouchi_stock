import 'package:oouchi_stock/domain/entities/item_type.dart';

/// 品種データを扱うリポジトリ
abstract class ItemTypeRepository {
  /// 品種一覧をリアルタイム監視する
  Stream<List<ItemType>> watchItemTypes();

  /// 品種一覧を1回取得する
  Future<List<ItemType>> fetchItemTypes();

  /// 品種を追加してIDを返す
  Future<String> addItemType(ItemType itemType);

  /// 既存の品種を更新する
  Future<void> updateItemType(ItemType itemType);

  /// 指定IDの品種を削除する
  Future<void> deleteItemType(int itemTypeId);
}
