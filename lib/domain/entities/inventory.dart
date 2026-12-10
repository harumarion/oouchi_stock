/// @brief Inventory: 在庫情報を表すエンティティ
///
/// 商品名・カテゴリ・品種・数量・容量・単位・月間消費量などの在庫データを保持する。
class Inventory {
  /// id: Firestore ドキュメントID
  final String id;

  /// itemName: 商品名
  final String itemName;

  /// category: カテゴリ名
  final String category;

  /// itemType: 品種名
  final String itemType;

  /// quantity: 数量
  final double quantity;

  /// volume: 1個あたりの容量
  final double volume;

  /// totalVolume: 総容量
  final double totalVolume;

  /// unit: 単位
  final String unit;

  /// note: 任意のメモ
  final String note;

  /// monthlyConsumption: 月あたりの消費量
  final double monthlyConsumption;

  /// createdAt: 作成日時
  final DateTime createdAt;

  /// @brief Inventory インスタンスを生成する
  /// @param id Firestore ドキュメントID
  /// @param itemName 商品名
  /// @param category カテゴリ名
  /// @param itemType 品種名
  /// @param quantity 数量
  /// @param volume 1個あたりの容量
  /// @param totalVolume 総容量
  /// @param unit 単位
  /// @param note 任意のメモ
  /// @param monthlyConsumption 月あたりの消費量
  /// @param createdAt 作成日時
  Inventory({
    required this.id,
    required this.itemName,
    required this.category,
    required this.itemType,
    required this.quantity,
    this.volume = 0,
    this.totalVolume = 0,
    required this.unit,
    this.note = '',
    this.monthlyConsumption = 0,
    required this.createdAt,
  });

  /// @brief ID を利用して等価比較を行う
  /// @param other 比較対象のオブジェクト
  /// @return 同一の型かつ ID が一致する場合は true、それ以外は false
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Inventory && runtimeType == other.runtimeType && id == other.id;

  /// @brief ID に基づくハッシュコードを取得する
  /// @return 在庫情報のハッシュコード
  @override
  int get hashCode => id.hashCode;

  /// @brief 数量と容量から総容量を再計算する
  /// @return 数量と1個あたり容量を乗算した総容量
  double calculateTotalVolume() => quantity * volume;
}
