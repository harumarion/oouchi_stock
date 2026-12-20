import 'dart:async';
import 'package:flutter/material.dart';
import 'package:oouchi_stock/presentation/viewmodels/item_type_settings_viewmodel.dart';
import 'package:oouchi_stock/domain/entities/item_type.dart';
import 'package:oouchi_stock/domain/entities/category.dart';
import 'package:oouchi_stock/presentation/pages/add_item_type_page.dart';
import 'package:oouchi_stock/presentation/pages/edit_item_type_page.dart';
import 'package:oouchi_stock/i18n/app_localizations.dart';

/// @brief 品種設定画面（ItemTypeSettingsPage）
///
/// 画面名: 品種設定画面
/// カテゴリ別タブで登録済み品種を一覧表示し、スワイプ削除・タップで編集画面遷移・FABで追加画面遷移を行う
class ItemTypeSettingsPage extends StatefulWidget {
  /// categories: タブ表示および品種追加・編集画面へ渡すカテゴリ一覧
  final List<Category> categories;

  /// @brief ItemTypeSettingsPage のコンストラクタ
  /// @param key ウィジェットキー
  /// @param categories カテゴリ一覧
  const ItemTypeSettingsPage({super.key, required this.categories});

  /// @brief 品種設定画面の状態管理クラスを生成する
  /// @return 生成された _ItemTypeSettingsPageState インスタンス
  @override
  State<ItemTypeSettingsPage> createState() => _ItemTypeSettingsPageState();
}

/// @brief ItemTypeSettingsPage の状態管理クラス
///
/// 品種一覧の監視、スワイプ削除処理、カテゴリ別タブリストの構築を担当する
class _ItemTypeSettingsPageState extends State<ItemTypeSettingsPage> {
  /// _viewModel: 品種一覧状態と削除処理を管理する ViewModel
  late final ItemTypeSettingsViewModel _viewModel;

  /// @brief 画面初期化時に ViewModel を生成して変更リスナーを登録する
  @override
  void initState() {
    super.initState();
    _viewModel = ItemTypeSettingsViewModel()
      ..addListener(() { if (mounted) setState(() {}); });
  }

  /// @brief 画面破棄時に ViewModel のリソースを解放する
  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  /// @brief スワイプ確定時に指定品種を削除し結果をスナックバーで通知する
  /// @param item 削除対象の品種エンティティ
  /// @return 削除処理完了を表す Future
  Future<void> _delete(ItemType item) async {
    setState(() {
      // スワイプ直後にカードを非表示にするためリストから削除
      _viewModel.list.removeWhere((e) => e.id == item.id);
    });
    try {
      await _viewModel.delete(item);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.deleted)),
        );
      }
    } catch (e) {
      debugPrint('品種削除失敗: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.deleteFailed)),
        );
      }
    }
  }

  /// @brief 指定カテゴリに属する品種一覧の ListView を構築する
  /// @param category 絞り込み対象のカテゴリ名
  /// @return スワイプ削除およびタップ編集遷移可能な ListView ウィジェット
  Widget _buildList(String category) {
    final items = _viewModel.list.where((e) => e.category == category).toList();
    return ListView(
      children: [
        for (final t in items)
          Dismissible(
            key: ValueKey(t.name),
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
            onDismissed: (_) => _delete(t),
            background: Container(
              color: Colors.red,
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.only(left: 16),
              child: const Icon(Icons.delete, color: Colors.white),
            ),
            child: ListTile(
              title: Text(t.name),
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EditItemTypePage(
                      itemType: t,
                      categories: widget.categories,
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  /// @brief 品種設定画面のUIを構築する
  /// @param context ビルドコンテキスト
  /// @return カテゴリタブ・品種リスト・追加FABを含む Scaffold ウィジェット
  @override
  Widget build(BuildContext context) {
    if (widget.categories.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(AppLocalizations.of(context)!.itemTypeSettingsTitle)),
        body: Center(child: Text(AppLocalizations.of(context)!.addCategory)),
      );
    }
    return DefaultTabController(
      length: widget.categories.length,
      child: Scaffold(
        appBar: AppBar(
          title: Text(AppLocalizations.of(context)!.itemTypeSettingsTitle),
          bottom: TabBar(
            isScrollable: true,
            tabs: [
              for (final c in widget.categories)
                SizedBox(
                  width: MediaQuery.of(context).size.width / 3,
                  child: Tab(text: c.name),
                )
            ],
          ),
        ),
        body: TabBarView(
          children: [
            for (final c in widget.categories) _buildList(c.name),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          heroTag: 'itemTypeFab',
          onPressed: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AddItemTypePage(categories: widget.categories),
              ),
            );
          },
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}
