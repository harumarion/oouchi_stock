import 'dart:developer';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:oouchi_stock/domain/entities/buy_list_condition_settings.dart';
import 'package:oouchi_stock/domain/entities/purchase_decision_settings.dart';
import 'package:oouchi_stock/domain/repositories/settings_repository.dart';

/// @brief 設定リポジトリ実装（SettingsRepositoryImpl）
///
/// SharedPreferences を用いてカテゴリ並び順、買い物リスト追加条件、買い時判定設定を永続化するリポジトリ実装。
class SettingsRepositoryImpl implements SettingsRepository {
  /// _categoryOrderKey: カテゴリの並び順IDリストを保存するキー
  static const _categoryOrderKey = 'category_order';

  /// _buyConditionTypeKey: 買い物リスト自動追加条件の種別インデックスを保存するキー
  static const _buyConditionTypeKey = 'buy_condition_type';

  /// _buyConditionThresholdKey: 買い物リスト自動追加の残量閾値を保存するキー
  static const _buyConditionThresholdKey = 'buy_condition_threshold';

  /// _buyConditionDaysKey: 買い物リスト自動追加の残り日数閾値を保存するキー
  static const _buyConditionDaysKey = 'buy_condition_days';

  /// _pdCautiousDaysKey: 買い時判定「慎重に検討」の日数基準を保存するキー
  static const _pdCautiousDaysKey = 'pd_cautious_days';

  /// _pdBestDaysKey: 買い時判定「買い時」の日数基準を保存するキー
  static const _pdBestDaysKey = 'pd_best_days';

  /// _pdDiscountPercentKey: 買い時判定の割引率基準を保存するキー
  static const _pdDiscountPercentKey = 'pd_discount_percent';

  /// @brief 保存されているカテゴリの並び順を読み込む（ホーム・在庫一覧画面表示時）
  /// @return カテゴリIDの並び順リスト（未保存・エラー時は空リスト）
  @override
  Future<List<int>> loadCategoryOrder() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getStringList(_categoryOrderKey);
      if (stored == null || stored.isEmpty) return [];
      return stored.map(int.tryParse).whereType<int>().toList();
    } catch (e, s) {
      log('loadCategoryOrder failed', error: e, stackTrace: s);
      return [];
    }
  }

  /// @brief カテゴリの並び順を保存する（カテゴリ設定画面で並び替え確定時）
  /// @param ids 保存するカテゴリIDの並び順リスト
  @override
  Future<void> saveCategoryOrder(List<int> ids) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        _categoryOrderKey,
        ids.map((e) => e.toString()).toList(),
      );
    } catch (e, s) {
      log('saveCategoryOrder failed', error: e, stackTrace: s);
      rethrow;
    }
  }

  /// @brief 買い物リスト自動追加条件設定を読み込む（設定画面・買い物リスト判定時）
  /// @return 読み込んだ買い物リスト条件設定（エラー時は既定値）
  @override
  Future<BuyListConditionSettings> loadBuyListConditionSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final typeIndex = prefs.getInt(_buyConditionTypeKey) ?? 0;
      final safeIndex = typeIndex.clamp(0, BuyListConditionType.values.length - 1);
      final threshold = prefs.getDouble(_buyConditionThresholdKey) ?? 0;
      final days = prefs.getInt(_buyConditionDaysKey) ?? 7;
      return BuyListConditionSettings(
        type: BuyListConditionType.values[safeIndex],
        threshold: threshold,
        days: days,
      );
    } catch (e, s) {
      log('loadBuyListConditionSettings failed', error: e, stackTrace: s);
      return const BuyListConditionSettings(
        type: BuyListConditionType.threshold,
        threshold: 0,
        days: 7,
      );
    }
  }

  /// @brief 買い物リスト自動追加条件設定を保存する（設定画面で条件保存時）
  /// @param settings 保存する買い物リスト条件設定
  @override
  Future<void> saveBuyListConditionSettings(
      BuyListConditionSettings settings) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_buyConditionTypeKey, settings.type.index);
      await prefs.setDouble(_buyConditionThresholdKey, settings.threshold);
      await prefs.setInt(_buyConditionDaysKey, settings.days);
    } catch (e, s) {
      log('saveBuyListConditionSettings failed', error: e, stackTrace: s);
      rethrow;
    }
  }

  /// @brief 買い時判定設定を読み込む（設定画面・買い時判定サービス利用時）
  /// @return 読み込んだ買い時判定設定（エラー時は既定値）
  @override
  Future<PurchaseDecisionSettings> loadPurchaseDecisionSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cautious = prefs.getInt(_pdCautiousDaysKey) ?? 3;
      final best = prefs.getInt(_pdBestDaysKey) ?? 3;
      final percent = prefs.getDouble(_pdDiscountPercentKey) ?? 10.0;
      return PurchaseDecisionSettings(
        cautiousDays: cautious,
        bestTimeDays: best,
        discountPercent: percent,
      );
    } catch (e, s) {
      log('loadPurchaseDecisionSettings failed', error: e, stackTrace: s);
      return const PurchaseDecisionSettings(
        cautiousDays: 3,
        bestTimeDays: 3,
        discountPercent: 10.0,
      );
    }
  }

  /// @brief 買い時判定設定を保存する（設定画面で買い時設定保存時）
  /// @param settings 保存する買い時判定設定
  @override
  Future<void> savePurchaseDecisionSettings(
      PurchaseDecisionSettings settings) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_pdCautiousDaysKey, settings.cautiousDays);
      await prefs.setInt(_pdBestDaysKey, settings.bestTimeDays);
      await prefs.setDouble(_pdDiscountPercentKey, settings.discountPercent);
    } catch (e, s) {
      log('savePurchaseDecisionSettings failed', error: e, stackTrace: s);
      rethrow;
    }
  }
}
