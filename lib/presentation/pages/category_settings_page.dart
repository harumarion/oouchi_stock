import 'dart:async';
import 'dart:math';
import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:flutter/material.dart';
import 'package:oouchi_stock/i18n/app_localizations.dart';
import 'package:oouchi_stock/core/di/dependency_factory.dart';
import 'package:oouchi_stock/domain/entities/category.dart';
import 'package:oouchi_stock/domain/usecases/add_category.dart';
import 'package:oouchi_stock/domain/usecases/update_category.dart';
import 'package:oouchi_stock/domain/usecases/watch_categories.dart';
import 'package:oouchi_stock/presentation/pages/edit_category_page.dart';

/// @brief カテゴリ設定画面（CategorySettingsPage）
///
/// 画面名: カテゴリ設定画面
/// 登録済みカテゴリを一覧表示し、ドラッグ並べ替え・色変更・名前編集遷移・スワイプ削除・FABからの追加を行う
class CategorySettingsPage extends StatefulWidget {
  /// initial: 初期表示するカテゴリ一覧
  final List<Category> initial;

  /// onChanged: カテゴリ一覧や並び順が変更されたときのコールバック
  final ValueChanged<List<Category>> onChanged;

  /// @brief CategorySettingsPage のコンストラクタ
  /// @param key ウィジェットキー
  /// @param initial 初期カテゴリリスト
  /// @param onChanged カテゴリ変更通知コールバック
  const CategorySettingsPage({
    super.key,
    required this.initial,
    required this.onChanged,
  });

  /// @brief カテゴリ設定画面の状態管理クラスを生成する
  /// @return 生成された _CategorySettingsPageState インスタンス
  @override
  State<CategorySettingsPage> createState() => _CategorySettingsPageState();
}

/// @brief CategorySettingsPage の状態管理クラス
///
/// カテゴリ監視ストリーム購読、削除・色変更・追加ダイアログ・並べ替え保存処理を制御する
class _CategorySettingsPageState extends State<CategorySettingsPage> {
  /// _sub: カテゴリ一覧ストリームの購読オブジェクト
  late final StreamSubscription<List<Category>> _sub;

  /// _list: 画面に表示・並べ替えするカテゴリリスト
  List<Category> _list = [];

  /// _addUsecase: カテゴリ追加ユースケース（カテゴリ設定画面で追加ボタンを押したときに利用）
  final AddCategory _addUsecase =
      DependencyFactory.instance.createAddCategory();

  /// _updateUsecase: カテゴリ更新ユースケース（色変更時などに利用）
  final UpdateCategory _updateUsecase =
      DependencyFactory.instance.createUpdateCategory();

  /// _watchCategories: カテゴリ一覧をリアルタイム監視するユースケース
  final WatchCategories _watchCategories =
      DependencyFactory.instance.createWatchCategories();

  /// @brief 画面初期化時にカテゴリ監視ストリームを開始する
  @override
  void initState() {
    super.initState();
    _list = List.from(widget.initial);
    _sub = _watchCategories().listen((list) async {
      if (!mounted) return;
      setState(() {
        _list = list;
      });
      await DependencyFactory.instance
          .saveCategoryOrder(list.map((e) => e.id).toList());
      widget.onChanged(List.from(list));
    });
  }

  /// @brief 画面破棄時にストリーム購読をキャンセルする
  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }

  /// @brief スワイプ確定時に指定カテゴリを削除し結果をスナックバーで通知する
  /// @param category 削除対象のカテゴリ
  /// @return 処理完了を表す Future
  Future<void> _deleteCategory(Category category) async {
    try {
      await DependencyFactory.instance.categoryRepository
          .deleteCategory(category.id);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(AppLocalizations.of(context)!.deleted)));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(AppLocalizations.of(context)!.deleteFailed)));
      }
    }
  }

  /// @brief 色アイコンタップ時にカラーピッカーダイアログを開きカテゴリ色を更新する
  /// @param category 色を変更する対象カテゴリ
  /// @return 処理完了を表す Future
  Future<void> _changeColor(Category category) async {
    final loc = AppLocalizations.of(context)!;
    final baseColor = category.color == null
        ? Colors.blue
        : Color(int.parse('ff${category.color!.replaceFirst('#', '')}', radix: 16));
    final result = await showColorPickerDialog(
      context,
      baseColor,
      title: Text(loc.selectColor),
      showColorCode: true,
    );
    try {
      final hexColor =
          '#${result.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}';
      await _updateUsecase(
        Category(
          id: category.id,
          name: category.name,
          createdAt: category.createdAt,
          color: hexColor,
        ),
      );
    } catch (e) {
      debugPrint('色更新失敗: $e');
    }
  }

  /// @brief 追加ボタン押下時にカテゴリ名入力ダイアログを表示し新規カテゴリを追加する
  /// @return 処理完了を表す Future
  Future<void> _addCategoryDialog() async {
    final controller = TextEditingController();
    final loc = AppLocalizations.of(context)!;
    final name = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(loc.addCategory),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(labelText: loc.categoryName),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(loc.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: Text(loc.ok),
          ),
        ],
      ),
    );

    if (name == null || name.isEmpty) return;

    final category = Category(
      id: Random().nextInt(0xffffffff),
      name: name,
      createdAt: DateTime.now(),
      color: null,
    );
    await _addUsecase(category);
  }

  /// @brief カテゴリ設定画面のUIを構築する
  /// @param context ビルドコンテキスト
  /// @return 並べ替え・削除可能なリストと追加FABを含む Scaffold ウィジェット
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.categorySettingsTitle)),
      body: ReorderableListView(
        buildDefaultDragHandles: false,
        children: [
          for (var i = 0; i < _list.length; i++)
            Dismissible(
              key: ValueKey(_list[i].id),
              direction: DismissDirection.startToEnd,
              confirmDismiss: (_) async {
                final loc = AppLocalizations.of(context)!;
                final res = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    content: Text(loc.deleteConfirm),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: Text(loc.cancel),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: Text(loc.delete),
                      ),
                    ],
                  ),
                );
                return res ?? false;
              },
              // スワイプでカテゴリを削除する
              onDismissed: (_) {
                final c = _list[i];
                setState(() {
                  // 画面上から即座に削除するためリストから対象を除外
                  _list.remove(c);
                });
                _deleteCategory(c);
              },
              background: Container(
                color: Colors.red,
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.only(left: 16),
                child: const Icon(Icons.delete, color: Colors.white),
              ),
              child: Builder(builder: (context) {
                final c = _list[i];
                return ListTile(
                  leading: GestureDetector(
                    onTap: () => _changeColor(c),
                    child: c.color == null
                        ? const Icon(Icons.color_lens)
                        : Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              color: Color(
                                int.parse(
                                  'ff${c.color!.replaceFirst('#', '')}',
                                  radix: 16,
                                ),
                              ),
                              shape: BoxShape.circle,
                            ),
                          ),
                  ),
                  title: Text(c.name),
                  trailing: ReorderableDragStartListener(
                    index: i,
                    child: const Icon(Icons.drag_handle),
                  ),
                  // カテゴリをタップしたときに編集画面へ遷移
                  onTap: () async {
                    await Navigator.push<String>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditCategoryPage(category: c),
                      ),
                    );
                  },
                );
              }),
            ),
        ],
        onReorder: (oldIndex, newIndex) async {
          setState(() {
            if (newIndex > oldIndex) newIndex -= 1;
            final item = _list.removeAt(oldIndex);
            _list.insert(newIndex, item);
          });
          await DependencyFactory.instance
              .saveCategoryOrder(_list.map((e) => e.id).toList());
          widget.onChanged(List.from(_list));
        },
      ),
      floatingActionButton: FloatingActionButton(
        // カテゴリ設定画面専用のヒーロータグ
        heroTag: 'categoryFab',
        // 追加ボタン押下時に名前入力ダイアログを表示
        onPressed: _addCategoryDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}
