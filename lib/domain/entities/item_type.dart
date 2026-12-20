/// @brief ItemType: 品種（商品種別）を表すエンティティ
///
/// カテゴリ配下に紐づく商品の品種情報（ID・カテゴリ名・品種名・作成日時）を保持する。
class ItemType {
  /// id: 一意なID
  final int id;

  /// category: 所属するカテゴリ名
  final String category;

  /// name: 品種名
  final String name;

  /// createdAt: 作成日時
  final DateTime createdAt;

  /// @brief ItemType インスタンスを生成する
  /// @param id 一意なID
  /// @param category 所属するカテゴリ名
  /// @param name 品種名
  /// @param createdAt 作成日時
  ItemType({
    required this.id,
    required this.category,
    required this.name,
    required this.createdAt,
  });
}
