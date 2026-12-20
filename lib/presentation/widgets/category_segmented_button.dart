import 'package:flutter/material.dart';

import 'package:oouchi_stock/domain/entities/category.dart';

/// @brief カテゴリ切り替え用の共通 SegmentedButton ウィジェット
///
/// 画面名: 在庫一覧画面・買い物リスト画面・セール情報管理画面など
/// 登録済みカテゴリをタブ状に並べて選択切り替えイベントを通知する
class CategorySegmentedButton extends StatelessWidget {
  /// categories: 表示するカテゴリ一覧
  final List<Category> categories;

  /// index: 選択中のカテゴリインデックス
  final int index;

  /// onChanged: カテゴリ選択変更時のコールバック
  final ValueChanged<int> onChanged;

  /// @brief CategorySegmentedButton のコンストラクタ
  /// @param key ウィジェットキー
  /// @param categories 表示するカテゴリ一覧
  /// @param index 現在選択されているカテゴリインデックス
  /// @param onChanged カテゴリ選択変更時に呼ばれるコールバック
  const CategorySegmentedButton({
    super.key,
    required this.categories,
    required this.index,
    required this.onChanged,
  });

  /// @brief カテゴリ選択用 SegmentedButton を構築する
  /// @param context ビルドコンテキスト
  /// @return カテゴリ一覧を切り替える SegmentedButton ウィジェット
  @override
  Widget build(BuildContext context) {
    return SegmentedButton<int>(
      showSelectedIcon: false,
      segments: [
        for (var i = 0; i < categories.length; i++)
          ButtonSegment<int>(
            value: i,
            label: Text(categories[i].name),
          )
      ],
      selected: {index},
      onSelectionChanged: (s) => onChanged(s.first),
    );
  }
}
