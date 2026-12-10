import 'package:oouchi_stock/i18n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:oouchi_stock/core/utils/constants.dart';

/// @brief 単位文字列をローカライズされた表示文字列に変換するユーティリティ
///
/// データベースに保存されている日本語表記（"個", "本", "袋", "ロール",
/// "リットル", "ミリリットル", "グラム", "キログラム"）を defaultUnits と照合し、
/// 対応する言語リソースの文字列に変換して返す。未定義の単位はそのまま返す。
/// @param context ローカライズ取得用の BuildContext
/// @param unit データベースに保存されている日本語表記の単位文字列
/// @return ローカライズされた単位文字列
String localizeUnit(BuildContext context, String unit) {
  final loc = AppLocalizations.of(context)!;
  // 単位ごとにローカライズされた表示名を返す
  if (unit == defaultUnits[0]) {
    return loc.unitPiece;
  } else if (unit == defaultUnits[1]) {
    return loc.unitBottle;
  } else if (unit == defaultUnits[2]) {
    return loc.unitBag;
  } else if (unit == defaultUnits[3]) {
    return loc.unitRoll;
  } else if (unit == defaultUnits[4]) {
    return loc.unitLiter;
  } else if (unit == defaultUnits[5]) {
    return loc.unitMilliliter;
  } else if (unit == defaultUnits[6]) {
    return loc.unitGram;
  } else if (unit == defaultUnits[7]) {
    return loc.unitKilogram;
  } else {
    return unit;
  }
}
