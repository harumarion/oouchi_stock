/// @brief PriceInfo: セール情報を表すエンティティ
///
/// 在庫に紐づく価格調査情報（通常価格・セール価格・単価・店舗・セール期限など）を保持する。
class PriceInfo {
  /// id: ドキュメントID
  final String id;

  /// inventoryId: ひも付く在庫ID
  final String inventoryId;

  /// checkedAt: 調査日
  final DateTime checkedAt;

  /// category: カテゴリ名
  final String category;

  /// itemType: 品種名
  final String itemType;

  /// itemName: 商品名
  final String itemName;

  /// count: 購入数
  final double count;

  /// unit: 単位
  final String unit;

  /// volume: 1個あたり容量
  final double volume;

  /// totalVolume: 総容量
  final double totalVolume;

  /// regularPrice: 通常価格
  final double regularPrice;

  /// salePrice: セール価格
  final double salePrice;

  /// shop: 購入店舗
  final String shop;

  /// approvalUrl: 承認ページURL
  final String approvalUrl;

  /// memo: メモ
  final String memo;

  /// unitPrice: 単価
  final double unitPrice;

  /// expiry: セール期限
  final DateTime expiry;

  /// @brief PriceInfo インスタンスを生成する
  /// @param id ドキュメントID
  /// @param inventoryId ひも付く在庫ID
  /// @param checkedAt 調査日
  /// @param category カテゴリ名
  /// @param itemType 品種名
  /// @param itemName 商品名
  /// @param count 購入数
  /// @param unit 単位
  /// @param volume 1個あたり容量
  /// @param totalVolume 総容量
  /// @param regularPrice 通常価格
  /// @param salePrice セール価格
  /// @param shop 購入店舗
  /// @param approvalUrl 承認ページURL
  /// @param memo メモ
  /// @param unitPrice 単価
  /// @param expiry セール期限
  PriceInfo({
    required this.id,
    required this.inventoryId,
    required this.checkedAt,
    required this.category,
    required this.itemType,
    required this.itemName,
    required this.count,
    required this.unit,
    required this.volume,
    required this.totalVolume,
    required this.regularPrice,
    required this.salePrice,
    required this.shop,
    required this.approvalUrl,
    required this.memo,
    required this.unitPrice,
    required this.expiry,
  });

  /// @brief セール期限が指定日時より前かどうかを判定する
  /// @param date 判定基準となる日時
  /// @return セール期限が [date] より前の場合は true、それ以外は false
  bool isExpired(DateTime date) => expiry.isBefore(date);
}
