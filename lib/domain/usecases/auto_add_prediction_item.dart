import 'package:oouchi_stock/domain/entities/inventory.dart';
import 'package:oouchi_stock/domain/entities/price_info.dart';
import 'package:oouchi_stock/domain/entities/buy_item.dart';
import 'package:oouchi_stock/domain/usecases/add_prediction_item.dart';
import 'package:oouchi_stock/domain/usecases/purchase_decision.dart';

/// @brief 買い物予報リスト自動追加ユースケース
///
/// 在庫状態と価格情報をもとに購入判定を行い、慎重判定またはまとめ買い好機と判定された商品を買い物予報リストへ自動追加する
class AutoAddPredictionItem {
  /// _add: 買い物予報リストへアイテムを追加するユースケース
  final AddPredictionItem _add;

  /// _decide: 在庫と価格から購入タイミングを判定するユースケース
  final PurchaseDecision _decide;

  /// @brief コンストラクタ
  /// @param _add 買い物予報リスト追加ユースケース
  /// @param _decide 購入判定ユースケース
  AutoAddPredictionItem(this._add, this._decide);

  /// @brief 在庫と価格情報を評価し、必要であれば買い物予報リストへ自動追加する（在庫・価格更新時）
  /// @param inv 評価対象の在庫エンティティ
  /// @param price 関連する価格情報（未登録の場合は null）
  Future<void> call(Inventory inv, PriceInfo? price) async {
    final type = _decide(inv, price);
    if (type == PurchaseDecisionType.cautious ||
        type == PurchaseDecisionType.bulkOpportunity) {
      final reason = type == PurchaseDecisionType.cautious
          ? BuyItemReason.autoCautious
          : BuyItemReason.autoBulk;
      await _add(BuyItem(inv.itemName, inv.category, inv.id, reason));
    }
  }
}
