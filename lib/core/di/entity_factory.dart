import 'package:oouchi_stock/domain/entities/buy_item.dart';
import 'package:oouchi_stock/domain/entities/purchase_decision_settings.dart';
import 'package:oouchi_stock/domain/usecases/purchase_decision.dart';

/// エンティティおよび判定ロジック生成を担うファクトリクラス
class EntityFactory {
  EntityFactory._internal();

  /// シングルトンインスタンス
  static final EntityFactory instance = EntityFactory._internal();

  /// 買い物リストアイテムを生成
  BuyItem createBuyItem(
    String name,
    String category,
    String? inventoryId,
    BuyItemReason reason,
  ) =>
      BuyItem(name, category, inventoryId, reason);

  /// 購入判定ユースケースで利用する PurchaseDecision を生成
  PurchaseDecision createPurchaseDecision({
    required double threshold,
    required PurchaseDecisionSettings settings,
  }) =>
      PurchaseDecision(
        threshold,
        cautiousDays: settings.cautiousDays,
        bestTimeDays: settings.bestTimeDays,
        discountPercent: settings.discountPercent,
      );
}
