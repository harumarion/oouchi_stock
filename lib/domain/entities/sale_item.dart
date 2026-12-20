/// @brief SaleItem: セール情報を表すデータモデル（エンティティ）
///
/// セール商品の基本情報（商品名・品種・店舗・価格・期間・在庫数・推奨/最安値フラグ）を保持する。
class SaleItem {
  /// name: 商品名
  final String name;

  /// itemType: 品種名
  final String itemType;

  /// shop: 店舗名
  final String shop;

  /// regularPrice: 通常価格
  final double regularPrice;

  /// salePrice: セール価格
  final double salePrice;

  /// start: セール開始日
  final DateTime start;

  /// end: セール終了日
  final DateTime end;

  /// stock: 在庫数
  final int stock;

  /// recommended: おすすめフラグ
  final bool recommended;

  /// lowest: 最安値フラグ
  final bool lowest;

  /// @brief SaleItem インスタンスを生成する
  /// @param name 商品名
  /// @param itemType 品種名
  /// @param shop 店舗名
  /// @param regularPrice 通常価格
  /// @param salePrice セール価格
  /// @param start セール開始日
  /// @param end セール終了日
  /// @param stock 在庫数
  /// @param recommended おすすめフラグ（デフォルトは false）
  /// @param lowest 最安値フラグ（デフォルトは false）
  SaleItem({
    required this.name,
    required this.itemType,
    required this.shop,
    required this.regularPrice,
    required this.salePrice,
    required this.start,
    required this.end,
    required this.stock,
    this.recommended = false,
    this.lowest = false,
  });
}
