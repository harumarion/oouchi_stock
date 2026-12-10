import 'package:flutter/material.dart';
import 'package:oouchi_stock/domain/entities/buy_item.dart';
import 'package:oouchi_stock/domain/entities/category.dart';
import 'package:oouchi_stock/domain/entities/inventory.dart';
// 残り日数計算や在庫監視などは外部から関数として受け取る
import 'package:oouchi_stock/i18n/app_localizations.dart';
import 'package:oouchi_stock/presentation/pages/inventory_detail_page.dart';
import 'package:oouchi_stock/core/utils/inventory_display.dart';
import 'package:oouchi_stock/core/utils/buy_item_reason_label.dart';
import 'package:oouchi_stock/presentation/widgets/item_card.dart';
import 'package:oouchi_stock/presentation/widgets/number_text_form_field.dart';

/// @brief BuyListPage で使用される、買い物リストを表示するカードウィジェット
///
/// 画面名: BuyListPage（買い物リスト画面）
/// スワイプで削除・購入数入力、長押しで購入数入力、タップで在庫詳細画面へ遷移するイベントを管理する
class BuyListCard extends StatefulWidget {
  /// item: 表示する買い物データ
  final BuyItem item;

  /// categories: カテゴリ一覧。詳細画面遷移に利用する
  final List<Category> categories;

  /// watchInventory: 在庫監視関数（リアルタイムで在庫情報を取得）
  final Stream<Inventory?> Function(String id) watchInventory;

  /// calcDaysLeft: 残り日数計算関数
  final Future<int> Function(Inventory inv) calcDaysLeft;

  /// updateQuantity: 在庫数を更新する関数
  final Future<void> Function(String id, double amount, String type)
      updateQuantity;

  /// onRemove: 削除処理を実行するコールバック
  final void Function(BuyItem item) onRemove;

  /// @brief BuyListCard のコンストラクタ
  /// @param key ウィジェットキー
  /// @param item 表示する買い物アイテム
  /// @param categories カテゴリ一覧
  /// @param watchInventory 在庫情報をリアルタイムで取得する関数
  /// @param calcDaysLeft 在庫から残り日数を計算する関数
  /// @param updateQuantity 在庫数量を更新する関数
  /// @param onRemove 買い物リストから削除するコールバック
  const BuyListCard({
    super.key,
    required this.item,
    required this.categories,
    // 在庫情報をリアルタイムで取得する関数
    required this.watchInventory,
    // 在庫から残り日数を計算する関数
    required this.calcDaysLeft,
    // 在庫数量を更新する関数
    required this.updateQuantity,
    required this.onRemove,
  });

  /// @brief 買い物リストカードの状態管理クラスを生成する
  /// @return 生成された _BuyListCardState インスタンス
  @override
  State<BuyListCard> createState() => _BuyListCardState();
}

/// @brief BuyListCard の状態管理クラス
///
/// 買い物リスト画面におけるスワイプ削除・長押し購入入力・詳細画面遷移イベントを制御する
class _BuyListCardState extends State<BuyListCard> {
  /// _removed: 削除済みフラグ（スワイプ削除後にカードを非表示にするため使用）
  bool _removed = false;

  /// @brief 購入数入力ダイアログを表示する（買い物リスト画面でのスワイプ削除・長押し時）
  /// @param context ビルドコンテキスト
  /// @return 入力された購入数量（キャンセル時は null）
  Future<double?> _inputAmountDialog(BuildContext context) async {
    String value = '1';
    return showDialog<double>(
      context: context,
      builder: (context) {
          return StatefulBuilder(builder: (context, setState) {
            void add() {
              final v = double.tryParse(value) ?? 0;
              setState(() => value = (v + 1).toStringAsFixed(0));
            }

            void remove() {
              final v = double.tryParse(value) ?? 0;
              if (v > 0) {
                setState(() => value = (v - 1).toStringAsFixed(0));
              }
            }

          return AlertDialog(
            title: Text(AppLocalizations.of(context)!.boughtAmount),
            content: Row(
              children: [
                IconButton(onPressed: remove, icon: const Icon(Icons.remove)),
                Expanded(
                  child: NumberTextFormField(
                    key: ValueKey(value),
                    label: '',
                    initial: value,
                    onChanged: (v) => value = v,
                  ),
                ),
                IconButton(onPressed: add, icon: const Icon(Icons.add)),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(AppLocalizations.of(context)!.cancel),
              ),
              TextButton(
                onPressed: () {
                  final v = double.tryParse(value);
                  Navigator.pop(context, v);
                },
                child: Text(AppLocalizations.of(context)!.ok),
              ),
            ],
          );
        });
      },
    );
  }

  /// @brief カード長押し時に購入数入力ダイアログを表示し、在庫数量を更新する
  /// @param context ビルドコンテキスト
  /// @return 処理完了を表す Future
  Future<void> _onLongPress(BuildContext context) async {
    if (widget.item.inventoryId == null) return;
    final v = await _inputAmountDialog(context);
    if (v == null) return;
    try {
      await widget.updateQuantity(widget.item.inventoryId!, v, 'bought');
    } catch (_) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(AppLocalizations.of(context)!.updateFailed)));
    }
  }

  /// @brief カードを右スワイプしたときに呼ばれる削除確認および購入数更新処理
  /// @param context ビルドコンテキスト
  /// @return 削除を確定する場合は true、キャンセルまたは失敗時は false
  Future<bool> _confirmDismiss(BuildContext context) async {
    final loc = AppLocalizations.of(context)!;
    if (widget.item.inventoryId != null) {
      // 在庫と紐づく場合、購入数を入力してから削除
      final v = await _inputAmountDialog(context);
      if (v == null) return false;
      try {
        await widget.updateQuantity(widget.item.inventoryId!, v, 'bought');
      } catch (_) {
        // 更新失敗時はスナックバーで通知
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(loc.updateFailed)));
        return false;
      }
      return true;
    }
    return await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            content: Text(loc.confirmDelete),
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
        ) ??
        false;
  }

  /// @brief カードタップ時に在庫詳細画面へ遷移する
  /// @param context ビルドコンテキスト
  void _openDetail(BuildContext context) {
    if (widget.item.inventoryId == null) return;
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

  /// @brief 手入力アイテム用のリストタイルを構築する
  /// @param context ビルドコンテキスト
  /// @param loc ローカライズリソース
  /// @return 手入力アイテム表示用の ListTile ウィジェット
  Widget _buildManualTile(BuildContext context, AppLocalizations loc) {
    return ListTile(
      title: Text(
        widget.item.name,
        style: Theme.of(context).textTheme.titleMedium,
      ),
      subtitle: Text(
        widget.item.reason.label(loc),
        style: Theme.of(context).textTheme.bodySmall,
      ),
      onLongPress: () => _onLongPress(context),
    );
  }

  /// @brief 在庫に紐づく買い物アイテム用のリストタイルを構築する
  /// @param context ビルドコンテキスト
  /// @param inv 対象の在庫エンティティ
  /// @param days 予測残り日数
  /// @param loc ローカライズリソース
  /// @return 在庫情報付きリストタイルウィジェット
  Widget _buildInventoryTile(
      BuildContext context, Inventory inv, int days, AppLocalizations loc) {
    final subtitle =
        '${formatRemaining(context, inv)} ・ ${loc.daysLeft(days.toString())}';
    return ListTile(
      title: Text(
        '${inv.itemName} / ${inv.itemType}',
        style: Theme.of(context).textTheme.titleMedium,
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            subtitle,
            style:
                Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.black87),
          ),
          Text(
            widget.item.reason.label(loc),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
      onTap: () => _openDetail(context),
      onLongPress: () => _onLongPress(context),
    );
  }

  /// @brief 買い物リストカードウィジェットを構築する
  /// @param context ビルドコンテキスト
  /// @return スワイプ削除対応のカードウィジェット
  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    if (_removed) return const SizedBox.shrink();
    return ItemCard(
      key: ValueKey(widget.item.key),
      dismissDirection: DismissDirection.startToEnd,
      confirmDismiss: (_) => _confirmDismiss(context),
      onDismissed: (_) {
        setState(() {
          _removed = true;
        });
        widget.onRemove(widget.item);
      },
      child: widget.item.inventoryId == null
            ? _buildManualTile(context, loc)
            : StreamBuilder<Inventory?>(
                stream: widget.watchInventory(widget.item.inventoryId!),
                builder: (context, snapshot) {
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
                      final days = daysSnapshot.data ?? 0;
                      return _buildInventoryTile(context, inv, days, loc);
                    },
                  );
                },
              ),
    );
  }
}
