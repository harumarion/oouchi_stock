import 'package:oouchi_stock/i18n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:oouchi_stock/core/utils/constants.dart';

/// @brief 品種名をローカライズされた表示文字列に変換するユーティリティ
///
/// Firestore 上には日本語名で保存されているため、画面表示時に各言語へ変換する。
/// 現状は既定値の「その他」（itemTypeOther）のみ多言語変換し、それ以外はそのまま返す。
/// @param context ローカライズ取得用の BuildContext
/// @param type データベースに保存されている品種名
/// @return 画面表示用のローカライズ済み品種名
String localizeItemType(BuildContext context, String type) {
  final loc = AppLocalizations.of(context)!;
  switch (type) {
    case itemTypeOther:
      return loc.itemTypeOther;
    default:
      return type;
  }
}
