import 'package:oouchi_stock/domain/entities/buy_list_condition_settings.dart';
import 'package:oouchi_stock/domain/entities/purchase_decision_settings.dart';

/// アプリのローカル設定（並び順・判定条件など）を永続化するリポジトリ
abstract class SettingsRepository {
  /// カテゴリの並び順IDリストを読み込む
  Future<List<int>> loadCategoryOrder();

  /// カテゴリの並び順IDリストを保存する
  Future<void> saveCategoryOrder(List<int> ids);

  /// 買い物リスト抽出条件設定を読み込む
  Future<BuyListConditionSettings> loadBuyListConditionSettings();

  /// 買い物リスト抽出条件設定を保存する
  Future<void> saveBuyListConditionSettings(BuyListConditionSettings settings);

  /// 購入判定しきい値設定を読み込む
  Future<PurchaseDecisionSettings> loadPurchaseDecisionSettings();

  /// 購入判定しきい値設定を保存する
  Future<void> savePurchaseDecisionSettings(PurchaseDecisionSettings settings);
}
