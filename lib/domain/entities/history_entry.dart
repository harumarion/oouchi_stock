/// @brief HistoryEntry: 在庫履歴の1レコードを表すエンティティ
///
/// 在庫の増減や棚卸しなどの操作履歴（操作種別・変更量・前後総容量・日時）を保持する。
class HistoryEntry {
  /// type: 操作種別 (add/used/stocktake など)
  final String type;

  /// quantity: 変更した総容量
  final double quantity;

  /// timestamp: 操作日時
  final DateTime timestamp;

  /// before: 操作前の総容量
  final double before;

  /// after: 操作後の総容量
  final double after;

  /// diff: 増減量(総容量)
  final double diff;

  /// @brief HistoryEntry インスタンスを生成する
  /// @param type 操作種別 (add/used/stocktake など)
  /// @param quantity 変更した総容量
  /// @param timestamp 操作日時
  /// @param before 操作前の総容量
  /// @param after 操作後の総容量
  /// @param diff 増減量(総容量)
  HistoryEntry(this.type, this.quantity, this.timestamp,
      {this.before = 0, this.after = 0, this.diff = 0});
}
