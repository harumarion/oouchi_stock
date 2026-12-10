import 'package:oouchi_stock/domain/entities/buy_list_condition_settings.dart';
import 'package:oouchi_stock/domain/entities/purchase_decision_settings.dart';

/// @brief SettingsRepository: アプリのローカル設定（並び順・判定条件など）を永続化するリポジトリインターフェース
///
/// カテゴリの並び順、買い物リスト抽出条件、購入判定しきい値設定の読み書きを担当する。
abstract class SettingsRepository {
  /// @brief カテゴリの並び順IDリストを読み込む
  /// @return 保存されているカテゴリIDの並び順リスト
  Future<List<int>> loadCategoryOrder();

  /// @brief カテゴリの並び順IDリストを保存する
  /// @param ids 保存するカテゴリIDの並び順リスト
  Future<void> saveCategoryOrder(List<int> ids);

  /// @brief 買い物リスト抽出条件設定を読み込む
  /// @return 読み込まれた買い物予報抽出条件設定
  Future<BuyListConditionSettings> loadBuyListConditionSettings();

  /// @brief 買い物リスト抽出条件設定を保存する
  /// @param settings 保存する買い物予報抽出条件設定
  Future<void> saveBuyListConditionSettings(BuyListConditionSettings settings);

  /// @brief 購入判定しきい値設定を読み込む
  /// @return 読み込まれた購入判定しきい値設定
  Future<PurchaseDecisionSettings> loadPurchaseDecisionSettings();

  /// @brief 購入判定しきい値設定を保存する
  /// @param settings 保存する購入判定しきい値設定
  Future<void> savePurchaseDecisionSettings(PurchaseDecisionSettings settings);
}
