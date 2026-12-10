import 'package:flutter/widgets.dart';
import 'package:oouchi_stock/domain/entities/inventory.dart';
import 'package:oouchi_stock/i18n/app_localizations.dart';
import 'package:oouchi_stock/core/utils/unit_localization.dart';

/// @brief 在庫数量と総容量を画面表示用にフォーマットして返すユーティリティ
///
/// ホーム画面や買い物予報画面の在庫カード表示時に呼び出される。
/// 単位のローカライズを行い、totalVolume が 0 以下の場合は calculateTotalVolume() で再計算する。
/// @param context ローカライズ取得用の BuildContext
/// @param inv 表示対象の在庫エンティティ
/// @return 数量・単位・総容量を整形した表示用文字列
String formatRemaining(BuildContext context, Inventory inv) {
  final loc = AppLocalizations.of(context)!;
  final unit = localizeUnit(context, inv.unit);
  final count = inv.quantity.toStringAsFixed(1);
  // totalVolume が 0 の場合は数量と容量から計算
  final total = (inv.totalVolume > 0
          ? inv.totalVolume
          : inv.calculateTotalVolume())
      .toStringAsFixed(1);
  // remainingFormat の引数は (数量, 単位, 総容量) の順で指定する
  return loc.remainingFormat(count, unit, total);
}
