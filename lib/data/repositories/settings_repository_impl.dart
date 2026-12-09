import 'dart:developer';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:oouchi_stock/domain/entities/buy_list_condition_settings.dart';
import 'package:oouchi_stock/domain/entities/purchase_decision_settings.dart';
import 'package:oouchi_stock/domain/repositories/settings_repository.dart';

/// SharedPreferences を用いてアプリ設定を永続化するリポジトリ実装
class SettingsRepositoryImpl implements SettingsRepository {
  static const _categoryOrderKey = 'category_order';
  static const _buyConditionTypeKey = 'buy_condition_type';
  static const _buyConditionThresholdKey = 'buy_condition_threshold';
  static const _buyConditionDaysKey = 'buy_condition_days';
  static const _pdCautiousDaysKey = 'pd_cautious_days';
  static const _pdBestDaysKey = 'pd_best_days';
  static const _pdDiscountPercentKey = 'pd_discount_percent';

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
