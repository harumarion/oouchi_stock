import "package:flutter/material.dart";
import "package:oouchi_stock/i18n/app_localizations.dart";
import 'package:oouchi_stock/core/utils/inventory_display.dart';
import "package:oouchi_stock/presentation/widgets/scrolling_text.dart"; // 長いテキストを流すウィジェット
import "package:oouchi_stock/domain/entities/inventory.dart";
import 'package:oouchi_stock/presentation/widgets/number_text_form_field.dart';
import 'package:oouchi_stock/presentation/widgets/card_menu_button.dart';

/// @brief 在庫カードウィジェット
///
/// 画面名: ホーム画面（HomePage）、在庫一覧画面（InventoryPage）
/// 1つの在庫商品を表示し、カードタップで詳細画面へ遷移、メニューボタンから使用・購入・棚卸・買い物リスト追加イベントを提供する
class InventoryCard extends StatelessWidget {
  /// inventory: 表示対象の在庫データ
  final Inventory inventory;

  /// updateQuantity: 数量更新コールバック
  final Future<void> Function(String id, double amount, String type) updateQuantity;

  /// stocktake: 棚卸しコールバック
  final Future<void> Function(String id, double before, double after, double diff) stocktake;

  /// onTap: カードタップ時（詳細画面遷移など）に呼ばれるコールバック
  final VoidCallback? onTap; // 長押し時の詳細画面遷移などに使用

  /// buyOnly: 購入ボタンのみ表示するかどうか（未使用項目制御フラグ）
  final bool buyOnly;

  /// onAddToList: 買い物リストへ追加するときのコールバック
  final VoidCallback? onAddToList;

  /// @brief InventoryCard のコンストラクタ
  /// @param key ウィジェットキー
  /// @param inventory 表示する在庫エンティティ
  /// @param updateQuantity 在庫数量更新関数
  /// @param stocktake 棚卸し実行関数
  /// @param onTap カードタップ時の処理
  /// @param buyOnly 購入操作のみ表示する場合 true
  /// @param onAddToList 買い物リスト追加時の処理
  InventoryCard({
    super.key,
    required this.inventory,
    required this.updateQuantity,
    required this.stocktake,
    this.onTap,
    this.buyOnly = false,
    this.onAddToList,
  });

  /// @brief 在庫データから購入予測日を計算する
  /// @return 予測される在庫切れ日時
  DateTime _predictFromInventory() {
    if (inventory.monthlyConsumption <= 0) {
      return DateTime.now();
    }
    final days =
        (inventory.totalVolume / inventory.monthlyConsumption * 30).ceil();
    return DateTime.now().add(Duration(days: days));
  }

  /// @brief 予測日までの残り日数を計算する
  /// @param predicted 購入予測日時
  /// @return 0以上の残り日数
  int _daysLeft(DateTime predicted) {
    final diff = predicted.difference(DateTime.now()).inDays;
    return diff >= 0 ? diff : 0;
  }

  /// @brief 使用量・購入量・棚卸数値を入力させるダイアログを表示する
  /// @param context ビルドコンテキスト
  /// @param title ダイアログタイトル
  /// @param initialValue 初期入力値
  /// @return 入力された数量（キャンセル時は null）
  Future<double?> _inputAmountDialog(
    BuildContext context,
    String title,
    {double initialValue = 1.0}
  ) async {
    String value = initialValue.toStringAsFixed(1);
    return showDialog<double>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(title),
          content: NumberTextFormField(
            label: '',
            initial: value,
            onChanged: (v) => value = v,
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
      },
    );
  }

  /// @brief 在庫数量更新を実行し、失敗時にスナックバーでエラーを通知する
  /// @param context ビルドコンテキスト
  /// @param amount 増減数量
  /// @param type 更新種別（'used' または 'bought'）
  /// @return 処理完了を表す Future
  Future<void> _updateQuantity(
    BuildContext context,
    double amount,
    String type,
  ) async {
    try {
      await updateQuantity(inventory.id, amount, type);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.updateFailed)),
      );
    }
  }

  /// @brief 使った量メニューをタップしたときの処理
  /// @param context ビルドコンテキスト
  /// @return 処理完了を表す Future
  Future<void> onUsed(BuildContext context) async {
    final v = await _inputAmountDialog(
      context,
      AppLocalizations.of(context)!.usedAmount,
    );
    if (v == null) return;
    await _updateQuantity(context, -v, 'used');
  }

  /// @brief 買った量メニューをタップしたときの処理
  /// @param context ビルドコンテキスト
  /// @return 処理完了を表す Future
  Future<void> onBought(BuildContext context) async {
    final v = await _inputAmountDialog(
      context,
      AppLocalizations.of(context)!.boughtAmount,
    );
    if (v == null) return;
    await _updateQuantity(context, v, 'bought');
  }

  /// @brief 棚卸し（在庫数指定）メニューをタップしたときの処理
  /// @param context ビルドコンテキスト
  /// @return 処理完了を表す Future
  Future<void> onStock(BuildContext context) async {
    final v = await _inputAmountDialog(
      context,
      AppLocalizations.of(context)!.stockAmount,
      initialValue: inventory.quantity,
    );
    if (v == null) return;
    try {
      await stocktake(inventory.id, inventory.quantity, v, v - inventory.quantity);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.updateFailed)),
      );
    }
  }

  /// @brief メニューボタン押下時に操作一覧のボトムシートを表示する
  /// @param context ビルドコンテキスト
  void _showActions(BuildContext context) {
    // メニューボタンを押したときに操作一覧を表示するボトムシート
    final loc = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.inventory_2),
            title: Text(loc.stockAmount),
            onTap: () async {
              Navigator.pop(context);
              await onStock(context);
            },
          ),
          if (!buyOnly)
            ListTile(
              leading: const Icon(Icons.content_cut),
              title: Text(loc.usedAmount),
              onTap: () async {
                Navigator.pop(context);
                await onUsed(context);
              },
            ),
          ListTile(
            leading: const Icon(Icons.shopping_cart),
            title: Text(loc.boughtAmount),
            onTap: () async {
              Navigator.pop(context);
              await onBought(context);
            },
          ),
          if (onAddToList != null)
            ListTile(
              leading: const Icon(Icons.playlist_add),
              title: Text(loc.addToBuyList),
              onTap: () {
                Navigator.pop(context);
                onAddToList!();
              },
            ),
        ],
      ),
    );
  }

  /// @brief 在庫カードウィジェットを構築する
  /// @param context ビルドコンテキスト
  /// @return タップおよびメニュー操作を備えた Card ウィジェット
  @override
  Widget build(BuildContext context) {
    // ホーム画面や在庫一覧で表示される1商品のカードUI
    final predicted = _predictFromInventory();
    final dateText =
        AppLocalizations.of(context)!.daysLeft(_daysLeft(predicted).toString());
    return InkWell(
      // カードタップで詳細画面へ遷移
      onTap: onTap,
      child: Card(
        // 各画面でカード幅を統一するため間隔は上下のみ指定
        margin: const EdgeInsets.symmetric(vertical: 8),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // 商品情報表示エリア。長すぎる文字列は ScrollingText で横に流す
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ScrollingText(
                      // 在庫カードでは商品名の後に品種を表示
                      '${inventory.itemName} / ${inventory.itemType}',
                      // カードタイトル用フォントを利用
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    // 数量は単位を付けずに表示 -> 新関数でローカライズ
                    // 在庫一覧画面カードの数量と総容量をまとめて表示
                    Text(
                      formatRemaining(context, inventory),
                      // 在庫数などの情報には bodyMedium を使用
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: Colors.black87),
                    ),
                    // 予測ラベルを削除し、残り日数のみ表示する
                    Text(
                      dateText,
                      // 残り日数表示も同じく bodyMedium
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: Colors.black87),
                    ),
                  ],
                ),
              ),
              // 追加メニューを開く共通ボタン
              CardMenuButton(onPressed: () => _showActions(context)),
            ],
          ),
        ),
      ),
    );
  }
}
