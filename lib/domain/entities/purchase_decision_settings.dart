/// 購入判定に使用するしきい値設定を保持するエンティティ
class PurchaseDecisionSettings {
  /// 慎重判定となる残り日数
  final int cautiousDays;

  /// 最も買い時と判定する残り日数
  final int bestTimeDays;

  /// セール価格が通常価格より何パーセント安いと買い時とするか
  final double discountPercent;

  const PurchaseDecisionSettings({
    required this.cautiousDays,
    required this.bestTimeDays,
    required this.discountPercent,
  });
}
