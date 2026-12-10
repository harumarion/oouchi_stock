/// @brief Category: 商品カテゴリを表すエンティティ
///
/// 在庫やセール情報を分類するためのカテゴリ情報（ID・名前・作成日時・表示色）を保持する。
class Category {
  /// id: 一意なID
  final int id;

  /// name: カテゴリ名
  final String name;

  /// createdAt: 作成日時
  final DateTime createdAt;

  /// color: 表示色（任意）
  final String? color;

  /// @brief Category インスタンスを生成する
  /// @param id カテゴリの一意なID
  /// @param name カテゴリ名
  /// @param createdAt 作成日時
  /// @param color 表示色（任意）
  Category({
    required this.id,
    required this.name,
    required this.createdAt,
    this.color,
  });

  /// @brief ID を用いて等価比較を行う
  /// @param other 比較対象のオブジェクト
  /// @return 同一の型かつ ID が一致する場合は true、それ以外は false
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Category && runtimeType == other.runtimeType && id == other.id;

  /// @brief ID に基づくハッシュコードを取得する
  /// @return カテゴリのハッシュコード
  @override
  int get hashCode => id.hashCode;
}
