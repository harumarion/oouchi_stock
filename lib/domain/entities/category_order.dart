import 'package:oouchi_stock/domain/entities/category.dart';

/// 保存されたID順序に従ってカテゴリリストを並び替える純粋関数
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
