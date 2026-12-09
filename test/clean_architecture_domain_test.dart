import 'package:flutter_test/flutter_test.dart';
import 'package:oouchi_stock/domain/entities/buy_list_condition_settings.dart';
import 'package:oouchi_stock/domain/entities/category.dart';
import 'package:oouchi_stock/domain/entities/category_order.dart';
import 'package:oouchi_stock/domain/entities/inventory.dart';
import 'package:oouchi_stock/domain/entities/price_info.dart';
import 'package:oouchi_stock/domain/usecases/buy_list_strategy.dart';
import 'package:oouchi_stock/domain/usecases/purchase_decision.dart';
import 'package:oouchi_stock/domain/usecases/watch_categories.dart';
import 'test_helpers.dart';

Inventory _inv(String id, double totalVolume, {double consumption = 30}) {
  return Inventory(
    id: id,
    itemName: 'Item $id',
    category: '日用品',
    itemType: '洗剤',
    quantity: totalVolume,
    volume: 1,
    totalVolume: totalVolume,
    unit: '個',
    monthlyConsumption: consumption,
    createdAt: DateTime(2025, 1, 1),
  );
}

PriceInfo _price(double regular, double sale) {
  return PriceInfo(
    id: 'p1',
    inventoryId: '1',
    checkedAt: DateTime(2025, 1, 1),
    category: '日用品',
    itemType: '洗剤',
    itemName: 'Item 1',
    count: 1,
    unit: '個',
    volume: 1,
    totalVolume: 1,
    regularPrice: regular,
    salePrice: sale,
    shop: '店舗A',
    approvalUrl: '',
    memo: '',
    unitPrice: sale,
    expiry: DateTime(2025, 1, 10),
  );
}

void main() {
  group('sortCategoriesByOrder', () {
    test('空リストでも例外にならず空リストを返す', () {
      expect(sortCategoriesByOrder([], [1, 2]), isEmpty);
    });

    test('保存された順序に従い、未登録カテゴリは末尾に追加される', () {
      final now = DateTime(2025, 1, 1);
      final list = [
        Category(id: 1, name: 'A', createdAt: now),
        Category(id: 2, name: 'B', createdAt: now),
        Category(id: 3, name: 'C', createdAt: now),
      ];
      final sorted = sortCategoriesByOrder(list, [3, 1]);
      expect(sorted.map((e) => e.id).toList(), [3, 1, 2]);
    });
  });

  group('PurchaseDecision', () {
    final decision = PurchaseDecision(
      2,
      cautiousDays: 5,
      bestTimeDays: 3,
      discountPercent: 10,
    );

    test('regularPrice が 0 でもゼロ除算にならず安全に判定する', () {
      final result = decision(_inv('1', 10, consumption: 30), _price(0, 0));
      expect(result, PurchaseDecisionType.none);
    });

    test('在庫ゼロは emergency', () {
      expect(decision(_inv('1', 0), null), PurchaseDecisionType.emergency);
    });

    test('残り日数 <= bestTimeDays かつ割引率 >= 10% は bestTime', () {
      expect(
        decision(_inv('1', 2, consumption: 30), _price(100, 80)),
        PurchaseDecisionType.bestTime,
      );
    });

    test('残り日数 <= cautiousDays で割引なしは cautious', () {
      expect(
        decision(_inv('1', 4, consumption: 30), null),
        PurchaseDecisionType.cautious,
      );
    });

    test('在庫十分かつセール中は bulkOpportunity', () {
      expect(
        decision(_inv('1', 10, consumption: 30), _price(100, 80)),
        PurchaseDecisionType.bulkOpportunity,
      );
    });
  });

  group('BuyListStrategy & WatchCategories', () {
    test('ThresholdStrategy / PredictionDaysStrategy / OrStrategy が正しく抽出する',
        () async {
      final repo = FakeInventoryRepository([
        _inv('1', 1, consumption: 10), // 3日分
        _inv('2', 5, consumption: 10), // 15日分
      ]);

      final th = await createStrategy(const BuyListConditionSettings(
        type: BuyListConditionType.threshold,
        threshold: 2,
        days: 7,
      )).watch(repo).first;
      expect(th.map((e) => e.id), ['1']);

      final days = await createStrategy(const BuyListConditionSettings(
        type: BuyListConditionType.days,
        threshold: 0,
        days: 5,
      )).watch(repo).first;
      expect(days.map((e) => e.id), ['1']);

      final or = await createStrategy(const BuyListConditionSettings(
        type: BuyListConditionType.or,
        threshold: 2,
        days: 5,
      )).watch(repo).first;
      expect(or.map((e) => e.id), ['1']);
    });

    test('WatchCategories が並び順を適用してストリームを返す', () async {
      final now = DateTime(2025, 1, 1);
      final catRepo = FakeCategoryRepository([
        Category(id: 1, name: 'A', createdAt: now),
        Category(id: 2, name: 'B', createdAt: now),
      ]);
      final settingsRepo = FakeSettingsRepository()..categoryOrder = [2, 1];
      final uc = WatchCategories(catRepo, settingsRepo);
      final result = await uc().first;
      expect(result.map((e) => e.id).toList(), [2, 1]);
    });
  });
}
