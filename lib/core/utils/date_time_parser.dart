import 'package:cloud_firestore/cloud_firestore.dart';

/// @brief Firestore の Timestamp または ISO8601 形式文字列から DateTime を生成する
///
/// 値が Timestamp の場合は toDate() で変換し、文字列の場合は DateTime.tryParse を試みる。
/// 解析できない場合やその他の型の場合は現在時刻をフォールバックとして返す。
/// @param value 変換対象の日時データ（Timestamp、ISO8601 文字列、または任意の値）
/// @return 変換後の DateTime インスタンス
DateTime parseDateTime(dynamic value) {
  if (value is Timestamp) return value.toDate();
  if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
  return DateTime.now();
}
