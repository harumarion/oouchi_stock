import 'package:flutter/material.dart';
import 'package:oouchi_stock/i18n/app_localizations.dart';

/// @brief 入力値が正の数値かを検証するフォームバリデータ
///
/// double.tryParse で数値変換できない場合、または 0 以下の場合に
/// ローカライズされたエラーメッセージを返す。
/// @param context エラーメッセージ取得用の BuildContext
/// @param value フォームに入力された文字列
/// @return 検証エラー時はローカライズ済みメッセージ、正常時は null
String? positiveNumberValidator(BuildContext context, String? value) {
  final v = double.tryParse(value ?? '');
  if (v == null || v <= 0) {
    return AppLocalizations.of(context)!.positiveNumber;
  }
  return null;
}

/// @brief 入力値が0以上の数値かを検証するフォームバリデータ
///
/// double.tryParse で数値変換できない場合、または 0 未満の場合に
/// ローカライズされたエラーメッセージを返す。
/// @param context エラーメッセージ取得用の BuildContext
/// @param value フォームに入力された文字列
/// @return 検証エラー時はローカライズ済みメッセージ、正常時は null
String? nonNegativeNumberValidator(BuildContext context, String? value) {
  final v = double.tryParse(value ?? '');
  if (v == null || v < 0) {
    return AppLocalizations.of(context)!.nonNegativeNumber;
  }
  return null;
}
