import 'package:oouchi_stock/domain/entities/category.dart';

/// @brief 保存されたID順序に従ってカテゴリリストを並び替える純粋関数
///
/// 設定されたID順にカテゴリを並べ、順序リストに含まれない新規カテゴリ等は末尾に追加する。
/// @param list 並び替え対象のカテゴリ一覧
/// @param order 保存されたカテゴリIDの並び順リスト
/// @return 並び替え後の新しいカテゴリリスト
List<Category> sortCategoriesByOrder(List<Category> list, List<int> order) {
  if (list.isEmpty || order.isEmpty) return List<Category>.from(list);
  final map = {for (final c in list) c.id: c};
  final ordered = <Category>[
    for (final id in order)
      if (map.containsKey(id)) map[id]!,
  ];
  for (final c in list) {
    if (!order.contains(c.id)) {
      ordered.add(c);
    }
  }
  return ordered;
}
