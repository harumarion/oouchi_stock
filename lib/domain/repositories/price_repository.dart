import 'package:oouchi_stock/domain/entities/price_info.dart';

/// @brief PriceRepository: セール情報を扱うリポジトリインターフェース
///
/// 価格・セール情報の追加・更新・削除およびカテゴリ/品種ごとのリアルタイム監視を担当する。
abstract class PriceRepository {
  /// @brief セール情報を追加して生成されたIDを返す
  /// @param info 追加するセール情報
  /// @return 登録されたセール情報のドキュメントID
  Future<String> addPriceInfo(PriceInfo info);

  /// @brief セール情報を更新する
  /// @param info 更新後のセール情報
  Future<void> updatePriceInfo(PriceInfo info);

  /// @brief カテゴリ単位でセール情報を監視する
  /// @param category 監視対象のカテゴリ名
  /// @return 該当カテゴリのセール情報一覧を流すストリーム
  Stream<List<PriceInfo>> watchByCategory(String category);

  /// @brief カテゴリと品種でセール情報を監視する
  /// @param category 監視対象のカテゴリ名
  /// @param itemType 監視対象の品種名
  /// @return 条件に一致するセール情報一覧を流すストリーム
  Stream<List<PriceInfo>> watchByType(String category, String itemType);

  /// @brief 指定IDのセール情報を削除する
  /// @param id 削除対象のセール情報ドキュメントID
  Future<void> deletePriceInfo(String id);

  /// @brief 在庫IDに紐づくセール情報をすべて削除する
  /// @param inventoryId 削除対象となる紐づけ在庫ID
  Future<void> deleteByInventoryId(String inventoryId);
}
