/// @brief PurchaseDecisionSettings: 購入判定に使用するしきい値設定を保持するエンティティ
///
/// 慎重判定日数・買い時判定日数・割引率しきい値を管理し、購入推奨判定に利用される。
class PurchaseDecisionSettings {
  /// cautiousDays: 慎重判定となる残り日数
  final int cautiousDays;

  /// bestTimeDays: 最も買い時と判定する残り日数
  final int bestTimeDays;

  /// discountPercent: セール価格が通常価格より何パーセント安いと買い時とするか
  final double discountPercent;

  /// @brief PurchaseDecisionSettings インスタンスを生成する
  /// @param cautiousDays 慎重判定となる残り日数
  /// @param bestTimeDays 最も買い時と判定する残り日数
  /// @param discountPercent 買い時と判定する割引率（%）
  const PurchaseDecisionSettings({
    required this.cautiousDays,
    required this.bestTimeDays,
    required this.discountPercent,
  });
}
