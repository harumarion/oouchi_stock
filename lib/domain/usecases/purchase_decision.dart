import 'package:oouchi_stock/domain/entities/inventory.dart';
import 'package:oouchi_stock/domain/entities/price_info.dart';

/// @brief 購入判定結果の種別列挙型
///
/// 在庫量と価格情報に基づく購入タイミング判定の結果を表す
enum PurchaseDecisionType {
  /// none: 条件に当てはまらない場合
  none,

  /// emergency: 在庫ゼロ
  emergency,

  /// cautious: 残り日数が設定以下
  cautious,

  /// bulkOpportunity: 在庫十分でセール
  bulkOpportunity,

  /// bestTime: 残り日数が設定以下かつ十分な値引き
  bestTime,
}

/// @brief 購入タイミング判定ユースケース
///
/// 在庫の残量・消費ペースおよび価格情報の割引率をもとに、今買うべきか・様子見すべきかを判定する責務を持つ
class PurchaseDecision {
  /// threshold: まとめ買い判定の基準となる在庫量のしきい値
  final double threshold;

  /// cautiousDays: 慎重判定（そろそろ購入検討）となる残り日数
  final int cautiousDays;

  /// bestTimeDays: 買い時判定となる残り日数
  final int bestTimeDays;

  /// discountPercent: セール価格が通常価格より何パーセント安いと買い時とするかの基準値
  final double discountPercent;

  /// @brief コンストラクタ
  /// @param threshold 在庫量のしきい値
  /// @param cautiousDays 慎重判定となる残り日数
  /// @param bestTimeDays 買い時判定となる残り日数
  /// @param discountPercent 買い時判定の割引率（パーセント）
  PurchaseDecision(
    this.threshold, {
    required this.cautiousDays,
    required this.bestTimeDays,
    required this.discountPercent,
  });

  /// @brief 在庫の残量と月間消費量から残り日数を算出する
  /// @param inv 計算対象の在庫エンティティ
  /// @return 残り日数（月間消費量が0以下の場合は9999）
  int _daysLeft(Inventory inv) {
    if (inv.monthlyConsumption <= 0) return 9999;
    return (inv.totalVolume / inv.monthlyConsumption * 30).ceil();
  }

  /// @brief 在庫と価格情報から購入判定を実行する（自動追加・状態評価時）
  /// @param inv 判定対象の在庫エンティティ
  /// @param price 関連する価格情報（未登録の場合は null）
  /// @return 判定結果の PurchaseDecisionType
  PurchaseDecisionType call(Inventory inv, PriceInfo? price) {
    if (inv.totalVolume <= 0) {
      return PurchaseDecisionType.emergency;
    }
    final isSale = price != null &&
        price.regularPrice > 0 &&
        price.salePrice < price.regularPrice;
    final discount = (price != null && price.regularPrice > 0)
        ? (price.regularPrice - price.salePrice) / price.regularPrice * 100
        : 0.0;
    final days = _daysLeft(inv);

    if (days <= bestTimeDays &&
        isSale &&
        discount >= discountPercent) {
      return PurchaseDecisionType.bestTime;
    }
    if (days <= cautiousDays) {
      return PurchaseDecisionType.cautious;
    }
    if (inv.totalVolume > threshold && isSale) {
      return PurchaseDecisionType.bulkOpportunity;
    }
    return PurchaseDecisionType.none;
  }
}
