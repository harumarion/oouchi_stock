import 'package:flutter/material.dart';

/// @brief カテゴリ追加・編集画面で使用するカラー選択ウィジェット
///
/// 画面名: カテゴリ追加画面・カテゴリ編集画面
/// 候補カラー一覧を横スクロールで表示し、タップでカラーを選択するイベントを扱う
class ColorPicker extends StatelessWidget {
  /// colors: 選択候補となるカラーリスト
  final List<Color> colors;

  /// selected: 現在選択されているカラー
  final Color? selected;

  /// onSelected: カラータップ時に選択色を通知するコールバック
  final ValueChanged<Color> onSelected;

  /// @brief ColorPicker のコンストラクタ
  /// @param key ウィジェットキー
  /// @param colors 選択候補のカラーリスト
  /// @param selected 現在選択中のカラー
  /// @param onSelected カラー選択時のコールバック
  const ColorPicker({
    super.key,
    required this.colors,
    required this.selected,
    required this.onSelected,
  });

  /// @brief 横スクロール可能なカラー選択リストを構築する
  /// @param context ビルドコンテキスト
  /// @return カラー選択UIを含む SizedBox ウィジェット
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (final c in colors)
            GestureDetector(
              onTap: () => onSelected(c),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: 40,
                decoration: BoxDecoration(
                  color: c,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected != null && selected == c
                        ? Colors.black
                        : Colors.transparent,
                    width: 3,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
