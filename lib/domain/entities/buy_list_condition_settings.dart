/// @brief BuyListConditionType: 買い物予報の抽出条件の種類を表す列挙型
///
/// しきい値判定・残り日数判定・OR条件のいずれかを指定する。
enum BuyListConditionType {
  /// しきい値による判定
  threshold,
  /// 残り日数による判定
  days,
  /// しきい値または残り日数のOR判定
  or,
}

/// @brief BuyListConditionSettings: 買い物予報の条件設定を保持するエンティティ
///
/// 買い物リストや買い物予報への抽出時に使用する条件タイプ・しきい値・日数を管理する。
class BuyListConditionSettings {
  /// type: 条件タイプ
  final BuyListConditionType type;

  /// threshold: しきい値
  final double threshold;

  /// days: 日数条件
  final int days;

  /// @brief BuyListConditionSettings インスタンスを生成する
  /// @param type 抽出条件の種類
  /// @param threshold 判定に用いるしきい値
  /// @param days 判定に用いる残り日数
  const BuyListConditionSettings({
    required this.type,
    required this.threshold,
    required this.days,
  });
}
