import 'package:oouchi_stock/domain/entities/buy_item.dart';
import 'package:oouchi_stock/domain/entities/purchase_decision_settings.dart';
import 'package:oouchi_stock/domain/usecases/purchase_decision.dart';

/// @brief エンティティおよび判定ロジック生成を担うファクトリクラス
///
/// BuyItem や PurchaseDecision などのドメインオブジェクト生成を一元化する
class EntityFactory {
  /// @brief 外部からの直接インスタンス化を防ぐプライベートコンストラクタ
  EntityFactory._internal();

  /// instance: EntityFactory のシングルトンインスタンス
  static final EntityFactory instance = EntityFactory._internal();

  /// @brief 買い物リストアイテムを生成する
  /// @param name 商品名
  /// @param category カテゴリ名
  /// @param inventoryId 紐づく在庫ID（任意）
  /// @param reason 買い物リストへの追加理由
  /// @return 生成した BuyItem エンティティ
  BuyItem createBuyItem(
    String name,
    String category,
    String? inventoryId,
    BuyItemReason reason,
  ) =>
      BuyItem(name, category, inventoryId, reason);

  /// @brief 購入判定ユースケースで利用する PurchaseDecision を生成する
  /// @param threshold 残量判定のしきい値
  /// @param settings 購入判定に関する設定値
  /// @return 生成した PurchaseDecision インスタンス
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
