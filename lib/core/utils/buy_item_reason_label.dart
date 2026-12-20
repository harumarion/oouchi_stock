import 'package:oouchi_stock/domain/entities/buy_item.dart';
import 'package:oouchi_stock/i18n/app_localizations.dart';

/// @brief BuyItemReason 列挙値をローカライズ文字列へ変換する拡張
///
/// 買い物リスト画面などで購入理由ラベルを表示する際に利用する
extension BuyItemReasonLabel on BuyItemReason {
  /// @brief 購入理由の列挙値に対応するローカライズ済みラベル文字列を返す
  /// @param loc 多言語対応リソースインスタンス
  /// @return 購入理由に対応する表示用文字列
  String label(AppLocalizations loc) {
    switch (this) {
      case BuyItemReason.manual:
        return loc.reasonManual;
      case BuyItemReason.inventory:
        return loc.reasonInventory;
      case BuyItemReason.sale:
        return loc.reasonSale;
      case BuyItemReason.prediction:
        return loc.reasonPrediction;
      case BuyItemReason.autoEmergency:
        return loc.reasonAutoEmergency;
      case BuyItemReason.autoBestTime:
        return loc.reasonAutoBestTime;
      case BuyItemReason.autoCautious:
        return loc.reasonAutoCautious;
      case BuyItemReason.autoBulk:
        return loc.reasonAutoBulk;
    }
  }
}
