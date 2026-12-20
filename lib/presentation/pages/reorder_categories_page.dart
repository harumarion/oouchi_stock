import 'package:flutter/material.dart';
import 'package:oouchi_stock/i18n/app_localizations.dart';
import 'package:oouchi_stock/domain/entities/category.dart';

/// @brief カテゴリ並び替え画面（ReorderCategoriesPage）
///
/// 画面名: カテゴリ並び替え画面
/// ドラッグ操作でカテゴリの表示順を変更し、保存ボタン押下または戻る操作で変更後リストを返却する
class ReorderCategoriesPage extends StatefulWidget {
  /// categories: 並び替え対象の初期カテゴリ一覧
  final List<Category> categories;

  /// @brief ReorderCategoriesPage のコンストラクタ
  /// @param key ウィジェットキー
  /// @param categories 初期カテゴリ一覧
  const ReorderCategoriesPage({super.key, required this.categories});

  /// @brief カテゴリ並び替え画面の状態管理クラスを生成する
  /// @return 生成された _ReorderCategoriesPageState インスタンス
  @override
  State<ReorderCategoriesPage> createState() => _ReorderCategoriesPageState();
}

/// @brief ReorderCategoriesPage の状態管理クラス
///
/// 編集中のカテゴリ順序リスト保持、ドラッグ並び替え・保存・戻る操作を制御する
class _ReorderCategoriesPageState extends State<ReorderCategoriesPage> {
  /// _list: 画面内で編集中のカテゴリ並び順リスト
  late List<Category> _list;

  /// @brief 画面初期化時に受け取ったカテゴリ一覧をコピーして保持する
  @override
  void initState() {
    super.initState();
    _list = List.from(widget.categories);
  }

  /// @brief カテゴリ並び替え画面のUIを構築する
  /// @param context ビルドコンテキスト
  /// @return ReorderableListView と保存ボタンを含む WillPopScope ウィジェット
  @override
  Widget build(BuildContext context) {
    // 戻る操作でも現在の並び順を返すため WillPopScope でラップする
    return WillPopScope(
      onWillPop: () async {
        // Android の戻るボタン等で閉じた場合も並び順を保存
        Navigator.pop(context, _list);
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(AppLocalizations.of(context)!.reorder),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, _list),
              child: Text(AppLocalizations.of(context)!.save),
            )
          ],
        ),
        body: ReorderableListView(
          children: [
            for (final c in _list)
              ListTile(key: ValueKey(c.id), title: Text(c.name)),
          ],
          onReorder: (oldIndex, newIndex) {
            setState(() {
              if (newIndex > oldIndex) newIndex -= 1;
              final item = _list.removeAt(oldIndex);
              _list.insert(newIndex, item);
            });
          },
        ),
      ),
    );
  }
}
