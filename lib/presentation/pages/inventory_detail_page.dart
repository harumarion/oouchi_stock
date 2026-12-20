import 'package:flutter/material.dart';
import 'package:oouchi_stock/i18n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:oouchi_stock/presentation/viewmodels/inventory_detail_viewmodel.dart';
import 'package:oouchi_stock/domain/entities/category.dart';
import 'package:oouchi_stock/core/utils/unit_localization.dart';
import 'package:oouchi_stock/presentation/pages/edit_inventory_page.dart';
import 'package:oouchi_stock/domain/usecases/delete_inventory_with_relations.dart';
import 'package:oouchi_stock/core/di/dependency_factory.dart';

import "package:oouchi_stock/domain/entities/history_entry.dart";
import "package:oouchi_stock/domain/entities/inventory.dart";
import "package:oouchi_stock/domain/repositories/inventory_repository.dart";
/// @brief 商品詳細画面（InventoryDetailPage）
///
/// 画面名: 商品詳細画面
/// 商品画像プレースホルダー、在庫詳細情報、購入予測日、変更履歴の折りたたみ表示および編集・削除メニューを提供する
class InventoryDetailPage extends StatelessWidget {
  /// viewModel: 在庫詳細と履歴ストリームを取得する ViewModel
  final InventoryDetailViewModel viewModel;

  /// categories: カテゴリ一覧（プレースホルダー色や編集画面遷移時に利用）
  final List<Category> categories;

  /// @brief InventoryDetailPage のコンストラクタ
  /// @param key ウィジェットキー
  /// @param inventoryId 表示対象の在庫ID
  /// @param categories カテゴリ一覧
  /// @param repository 在庫リポジトリ（テスト差し替え用、任意）
  InventoryDetailPage({
    super.key,
    required String inventoryId, // 表示対象の在庫ID
    required this.categories, // カテゴリ一覧
    InventoryRepository? repository,
  }) : viewModel = InventoryDetailViewModel(inventoryId: inventoryId, repository: repository);

  /// @brief 商品詳細画面のUIを構築する
  /// @param context ビルドコンテキスト
  /// @return 在庫詳細・操作メニュー・履歴一覧を含む Scaffold ウィジェット
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Inventory?>(
      stream: viewModel.inventoryStream(),
      builder: (context, invSnapshot) {
        if (invSnapshot.hasError) {
          final err = invSnapshot.error?.toString() ?? 'unknown';
          return Scaffold(body: Center(child: Text(AppLocalizations.of(context)!.loadError(err))));
        }
        if (invSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final inv = invSnapshot.data;
        if (inv == null) {
          return Scaffold(body: Center(child: Text(AppLocalizations.of(context)!.loadError('not found'))));
        }
        return Scaffold(
          appBar: AppBar(
            title: Text(inv.itemName),
            actions: [
              // 画面右上のメニュー。編集・削除操作をまとめる
              PopupMenuButton<String>(
                onSelected: (value) async {
                  if (value == 'edit') {
                    // 編集画面を開く
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditInventoryPage(
                          id: viewModel.inventoryId,
                          itemName: inv.itemName,
                          category: categories.firstWhere(
                            (e) => e.name == inv.category,
                            orElse: () => Category(id: 0, name: inv.category, createdAt: DateTime.now(), color: null),
                          ),
                          itemType: inv.itemType,
                          quantity: inv.quantity,
                          volume: inv.volume,
                          unit: inv.unit,
                          note: inv.note,
                        ),
                      ),
                    );
                  } else if (value == 'delete') {
                    final res = await showDialog<bool>(
                      context: context,
                      builder: (_) => AlertDialog(
                        content: Text(AppLocalizations.of(context)!.deleteConfirm),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: Text(AppLocalizations.of(context)!.cancel),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: Text(AppLocalizations.of(context)!.delete),
                          ),
                        ],
                      ),
                    );
                    if (res == true) {
                      try {
                        // 商品詳細画面の削除メニュー選択時に依存をファクトリ経由で注入
                        final deleter =
                            DependencyFactory.instance
                                .createDeleteInventoryWithRelations();
                        await deleter(inv.id);
                        if (context.mounted) Navigator.pop(context);
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(AppLocalizations.of(context)!.deleteFailed)),
                          );
                        }
                      }
                    }
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'edit',
                    child: Text(AppLocalizations.of(context)!.edit),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text(AppLocalizations.of(context)!.delete),
                  ),
                ],
              )
            ],
          ),
          body: StreamBuilder<List<HistoryEntry>>(
            stream: viewModel.historyStream(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final list = snapshot.data!;
              DateTime predicted;
              if (inv.monthlyConsumption <= 0) {
                predicted = DateTime.now();
              } else {
                final days =
                    (inv.totalVolume / inv.monthlyConsumption * 30).ceil();
                predicted = DateTime.now().add(Duration(days: days));
              }
              final textStyle = Theme.of(context).textTheme.bodyLarge;
              Color color = Colors.grey;
              final cat = categories.firstWhere(
                (c) => c.name == inv.category,
                orElse: () => Category(
                  id: 0,
                  name: inv.category,
                  createdAt: DateTime.now(),
                  color: null,
                ),
              );
              if (cat.color != null) {
                color = Color(int.parse('ff${cat.color!.replaceFirst('#', '')}', radix: 16));
              }
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // 商品画像またはカテゴリカラーのプレースホルダー
                  Container(
                    key: const Key('itemImage'),
                    height: 200,
                    color: color,
                  ),
                  ListTile(
                    title: Text(AppLocalizations.of(context)!.category, style: textStyle),
                    trailing: Text(inv.category, style: textStyle),
                  ),
                  ListTile(
                    title: Text(AppLocalizations.of(context)!.itemType, style: textStyle),
                    trailing: Text(inv.itemType, style: textStyle),
                  ),
                  ListTile(
                    title: Text(AppLocalizations.of(context)!.quantity, style: textStyle),
                    trailing: Text(inv.quantity.toStringAsFixed(1), style: textStyle),
                  ),
                  ListTile(
                    title: Text(AppLocalizations.of(context)!.volume, style: textStyle),
                    trailing: Text('${inv.volume.toStringAsFixed(1)}${localizeUnit(context, inv.unit)}', style: textStyle),
                  ),
                  ListTile(
                    title: Text(AppLocalizations.of(context)!.totalVolumeLabel, style: textStyle),
                    trailing: Text('${inv.totalVolume.toStringAsFixed(1)}${localizeUnit(context, inv.unit)}', style: textStyle),
                  ),
                  ListTile(
                    title: Text(AppLocalizations.of(context)!.monthlyConsumption, style: textStyle),
                    trailing: Text(inv.monthlyConsumption.toStringAsFixed(1), style: textStyle),
                  ),
                  ListTile(
                    title: Text(AppLocalizations.of(context)!.predictLabel, style: textStyle),
                    trailing: Text(_formatDate(predicted), style: textStyle),
                  ),
                  ExpansionTile(
                    title: Text(AppLocalizations.of(context)!.history, style: textStyle),
                    children: [
                      for (final e in list)
                        _buildHistoryTile(context, e, localizeUnit(context, inv.unit)),
                    ],
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }


  /// @brief 日時を表示用の文字列（yyyy/MM/dd HH:mm）へフォーマットする
  /// @param date フォーマット対象の日時
  /// @return フォーマット済み日時文字列
  String _formatDate(DateTime date) {
    return DateFormat('yyyy/MM/dd HH:mm').format(date);
  }

  /// @brief 履歴エントリ1件を表示するウィジェットを構築する
  /// @param context 表示に利用する BuildContext
  /// @param e 履歴データ
  /// @param unit 容量の単位
  /// @return 日時・種別・増減数量を表示する Column ウィジェット
  Widget _buildHistoryTile(
      BuildContext context, HistoryEntry e, String unit) {
    final diffSign = e.diff >= 0 ? '+' : '-';
    // 数量履歴は単位を付けずに表示
    final quantityText = '${e.before.toStringAsFixed(1)} -> ${e.after.toStringAsFixed(1)} ($diffSign${e.diff.abs().toStringAsFixed(1)})';
    final color = e.diff >= 0 ? Colors.green : Colors.red;
    // 履歴行のテキストスタイル
    final style = Theme.of(context).textTheme.bodyLarge!;
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: Text(_formatDate(e.timestamp), style: style)),
            Expanded(child: Center(child: Text(_typeLabel(e.type), style: style))),
            Expanded(
              child: Text(
                quantityText,
                textAlign: TextAlign.right,
                style: style.copyWith(color: color),
              ),
            ),
          ],
        ),
        Divider(height: 1, color: Colors.grey[300]),
      ],
    );
  }

  /// @brief 履歴種別コードを日本語表示ラベルへ変換する
  /// @param type 履歴種別コード（'stocktake', 'add', 'bought', 'used' など）
  /// @return 表示用の種別ラベル文字列
  String _typeLabel(String type) {
    switch (type) {
      case 'stocktake':
        return '棚卸';
      case 'add':
        return '追加';
      case 'bought':
        return '購入';
      case 'used':
        return '使用';
      default:
        return type;
    }
  }
}
