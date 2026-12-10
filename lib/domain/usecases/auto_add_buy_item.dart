import 'package:oouchi_stock/domain/entities/inventory.dart';
import 'package:oouchi_stock/domain/entities/price_info.dart';
import 'package:oouchi_stock/domain/entities/buy_item.dart';
import 'package:oouchi_stock/domain/usecases/add_buy_item.dart';
import 'package:oouchi_stock/domain/usecases/purchase_decision.dart';

/// @brief 買い物リスト自動追加ユースケース
///
/// 在庫状態と価格情報をもとに購入判定を行い、緊急または買い時と判定された商品を買い物リストへ自動追加する
class AutoAddBuyItem {
  /// _add: 買い物リストへアイテムを追加するユースケース
  final AddBuyItem _add;

  /// _decide: 在庫と価格から購入タイミングを判定するユースケース
  final PurchaseDecision _decide;

  /// @brief コンストラクタ
  /// @param _add 買い物リスト追加ユースケース
  /// @param _decide 購入判定ユースケース
  AutoAddBuyItem(this._add, this._decide);

  /// @brief 在庫と価格情報を評価し、必要であれば買い物リストへ自動追加する（在庫・価格更新時）
  /// @param inv 評価対象の在庫エンティティ
  /// @param price 関連する価格情報（未登録の場合は null）
  Future<void> call(Inventory inv, PriceInfo? price) async {
    final type = _decide(inv, price);
    if (type == PurchaseDecisionType.emergency ||
        type == PurchaseDecisionType.bestTime) {
      final reason = type == PurchaseDecisionType.emergency
          ? BuyItemReason.autoEmergency
          : BuyItemReason.autoBestTime;
      await _add(BuyItem(inv.itemName, inv.category, inv.id, reason));
    }
  }
}
