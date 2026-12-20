import 'package:oouchi_stock/domain/entities/item_type.dart';

/// @brief ItemTypeRepository: 品種データを扱うリポジトリインターフェース
///
/// 商品の品種情報のリアルタイム監視・取得・追加・更新・削除・初期データ投入を担当する。
abstract class ItemTypeRepository {
  /// @brief 品種一覧をリアルタイム監視する
  /// @return 品種一覧を流すストリーム
  Stream<List<ItemType>> watchItemTypes();

  /// @brief 品種一覧を1回取得する
  /// @return 取得した品種一覧
  Future<List<ItemType>> fetchItemTypes();

  /// @brief 品種を追加して生成されたIDを返す
  /// @param itemType 追加する品種情報
  /// @return 登録された品種のID文字列
  Future<String> addItemType(ItemType itemType);

  /// @brief 既存の品種を更新する
  /// @param itemType 更新後の品種情報
  Future<void> updateItemType(ItemType itemType);

  /// @brief 指定IDの品種を削除する
  /// @param itemTypeId 削除対象の品種ID
  Future<void> deleteItemType(int itemTypeId);

  /// @brief 品種が未登録の場合にデフォルト品種を一括登録する
  Future<void> insertDefaultsIfEmpty();
}
