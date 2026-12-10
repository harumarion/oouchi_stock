import 'package:flutter/material.dart';
import 'package:oouchi_stock/domain/entities/buy_item.dart';
import 'package:oouchi_stock/domain/entities/category.dart';
import 'package:oouchi_stock/domain/entities/inventory.dart';
import 'package:oouchi_stock/i18n/app_localizations.dart';
import 'package:oouchi_stock/presentation/pages/inventory_detail_page.dart';
import 'package:oouchi_stock/core/utils/inventory_display.dart';
import 'package:oouchi_stock/core/utils/buy_item_reason_label.dart';
import 'package:oouchi_stock/presentation/widgets/item_card.dart';
import 'package:oouchi_stock/presentation/widgets/card_menu_button.dart';

/// @brief 買い物予報画面で使用するカードウィジェット
///
/// 画面名: 買い物予報画面（PredictionPage / BuyListPage 内予報タブ等）
/// 右スワイプで予報リストから削除、タップで在庫詳細画面へ遷移、メニューボタンで買い物リストへ追加する処理を持つ
class PredictionCard extends StatefulWidget {
  /// item: 表示する買い物予報アイテム
  final BuyItem item;

  /// categories: カテゴリ一覧。詳細画面遷移に利用する
  final List<Category> categories;

  /// watchInventory: 在庫監視ストリーム取得関数
  final Stream<Inventory?> Function(String id) watchInventory;

  /// addToBuyList: 買い物リストへ追加する処理
  final Future<void> Function(BuyItem item) addToBuyList;

  /// removePrediction: 予報リストから削除する処理
  final Future<void> Function(BuyItem item) removePrediction;

  /// calcDaysLeft: 残り日数計算処理
  final Future<int> Function(Inventory inv) calcDaysLeft;

  /// @brief PredictionCard のコンストラクタ
  /// @param key ウィジェットキー
  /// @param item 表示する予報アイテム
  /// @param categories カテゴリ一覧
  /// @param watchInventory 在庫情報監視ストリーム関数
  /// @param addToBuyList 買い物リスト追加関数
  /// @param removePrediction 予報リスト削除関数
  /// @param calcDaysLeft 残り日数計算関数
  const PredictionCard({
    super.key,
    required this.item,
    required this.categories,
    required this.watchInventory,
    required this.addToBuyList,
    required this.removePrediction,
    required this.calcDaysLeft,
  });

  /// @brief 買い物予報カードの状態管理クラスを生成する
  /// @return 生成された _PredictionCardState インスタンス
  @override
  State<PredictionCard> createState() => _PredictionCardState();
}

/// @brief PredictionCard の状態管理クラス
///
/// 予報カードの削除状態・詳細遷移・メニューボトムシート操作を制御する
class _PredictionCardState extends State<PredictionCard> {
  /// _removed: 削除後に非表示にするためのフラグ
  bool _removed = false;

  /// @brief カードタップ時に在庫詳細画面を開く
  /// @param context ビルドコンテキスト
  void _openDetail(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => InventoryDetailPage(
          inventoryId: widget.item.inventoryId!,
          categories: widget.categories,
        ),
      ),
    );
  }

  /// @brief メニューボタン押下時に操作一覧のボトムシートを表示する
  ///
  /// 買い物予報画面では「買い物リストへ追加」のみ表示し、タップ時に買い物リストへ追加して予報から削除する
  /// @param context ビルドコンテキスト
  /// @param inv 対象の在庫エンティティ
  void _showActions(BuildContext context, Inventory inv) {
    final loc = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 買い物リストへ追加
          ListTile(
            leading: const Icon(Icons.playlist_add),
            title: Text(loc.addToBuyList),
            onTap: () async {
              Navigator.pop(context);
              await widget.addToBuyList(
                BuyItem(inv.itemName, inv.category, inv.id,
                    BuyItemReason.prediction),
              );
              await widget.removePrediction(widget.item);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(loc.addedBuyItem)),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  /// @brief 買い物予報カードウィジェットを構築する
  /// @param context ビルドコンテキスト
  /// @return スワイプ削除および詳細遷移に対応したカードウィジェット
  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    if (_removed) return const SizedBox.shrink();
    return ItemCard(
      key: ValueKey(widget.item.key),
      dismissDirection: DismissDirection.startToEnd,
      onDismissed: (_) {
        setState(() { _removed = true; });
        widget.removePrediction(widget.item);
      },
      child: StreamBuilder<Inventory?>(
        stream: widget.watchInventory(widget.item.inventoryId!),
        builder: (context, snapshot) {
          // 在庫がまだ取得できない場合もカードとして表示する
          if (!snapshot.hasData) {
            return ListTile(
              title: Text(
                widget.item.name,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              // 詳細画面へ遷移するタップイベント
              onTap: () => _openDetail(context),
            );
          }
          final inv = snapshot.data!;
          return FutureBuilder<int>(
            future: widget.calcDaysLeft(inv),
            builder: (context, daysSnapshot) {
              final daysText = daysSnapshot.hasData
                  ? ' ・ ${loc.daysLeft(daysSnapshot.data!.toString())}'
                  : '';
              // 数量は単位を付けずに表示 -> 新関数でローカライズ
              // 予報画面カードで在庫数量と総容量をまとめて表示
              final subtitle =
                  '${formatRemaining(context, inv)}$daysText';

              return ListTile(
                // 商品名と品種の表示
                title: Text(
                  '${inv.itemName} / ${inv.itemType}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      subtitle,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: Colors.black87),
                    ),
                    Text(
                      widget.item.reason.label(loc),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                // タップで在庫詳細を開く
                onTap: () => _openDetail(context),
                // メニューボタンを押すとボトムシートで操作一覧を表示
                trailing: CardMenuButton(
                  onPressed: () => _showActions(context, inv),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
