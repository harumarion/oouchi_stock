import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oouchi_stock/core/di/repository_factory.dart';
import 'package:oouchi_stock/domain/entities/buy_item.dart';
import 'package:oouchi_stock/domain/entities/category.dart';
import 'package:oouchi_stock/presentation/pages/buy_list_condition_settings_page.dart';
import 'package:oouchi_stock/presentation/pages/home_page.dart';
import 'package:oouchi_stock/presentation/pages/inventory_page.dart';
import 'package:oouchi_stock/presentation/pages/purchase_decision_settings_page.dart';
import 'package:oouchi_stock/presentation/viewmodels/home_page_viewmodel.dart';
import 'package:oouchi_stock/presentation/viewmodels/inventory_page_viewmodel.dart';
import 'package:oouchi_stock/presentation/viewmodels/price_list_viewmodel.dart';
import 'test_helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    RepositoryFactory.instance.resetForTest();
  });

  group('ViewModel (Firestore非依存)', () {
    test('InventoryPageViewModel がカテゴリを読み込み並び順を適用する', () async {
      final now = DateTime(2025, 1, 1);
      final catRepo = FakeCategoryRepository([
        Category(id: 1, name: '日用品', createdAt: now),
        Category(id: 2, name: '食品', createdAt: now),
      ]);
      final settingsRepo = FakeSettingsRepository()..categoryOrder = [2, 1];
      setupCleanArchitectureTest(
        categoryRepository: catRepo,
        settingsRepository: settingsRepo,
      );

      final vm = InventoryPageViewModel();
      await vm.loadCategories(null);
      await Future<void>.delayed(Duration.zero);

      expect(vm.categoriesLoaded, true);
      expect(vm.categories.map((e) => e.name).toList(), ['食品', '日用品']);
      vm.dispose();
    });

    test('HomePageViewModel がカテゴリと条件設定を読み込む', () async {
      final now = DateTime(2025, 1, 1);
      setupCleanArchitectureTest(
        categoryRepository: FakeCategoryRepository([
          Category(id: 1, name: '日用品', createdAt: now),
        ]),
      );

      final vm = HomePageViewModel();
      await vm.loadCondition();
      await vm.loadCategories(null);
      await Future<void>.delayed(Duration.zero);

      expect(vm.conditionSettings, isNotNull);
      expect(vm.categoriesLoaded, true);
      expect(vm.categories.length, 1);
      vm.dispose();
    });

    test('PriceListViewModel がカテゴリを読み込む', () async {
      final now = DateTime(2025, 1, 1);
      setupCleanArchitectureTest(
        categoryRepository: FakeCategoryRepository([
          Category(id: 1, name: '日用品', createdAt: now),
        ]),
      );

      final vm = PriceListViewModel();
      await vm.load();
      await Future<void>.delayed(Duration.zero);

      expect(vm.loaded, true);
      expect(vm.categories.length, 1);
      vm.dispose();
    });
  });

  group('主要画面ウィジェットテスト (Fake Repository)', () {
    testWidgets('InventoryPage がカテゴリ未登録時に案内を表示する', (tester) async {
      setupCleanArchitectureTest();
      await tester.pumpWidget(wrapWithApp(const InventoryPage()));
      await tester.pumpAndSettle();

      expect(find.byType(ElevatedButton), findsOneWidget);
    });

    testWidgets('HomePage が予報アイテムありのときに表示される', (tester) async {
      final now = DateTime(2025, 1, 1);
      setupCleanArchitectureTest(
        categoryRepository: FakeCategoryRepository([
          Category(id: 1, name: '日用品', createdAt: now),
        ]),
        buyPredictionRepository: FakeBuyPredictionRepository([
          BuyItem('洗剤', '日用品', 'inv-1', BuyItemReason.prediction),
        ]),
      );

      await tester.pumpWidget(wrapWithApp(const HomePage()));
      await tester.pumpAndSettle();

      expect(find.text('洗剤'), findsOneWidget);
    });

    testWidgets('BuyListConditionSettingsPage と PurchaseDecisionSettingsPage が表示される',
        (tester) async {
      setupCleanArchitectureTest();
      await tester.pumpWidget(wrapWithApp(const BuyListConditionSettingsPage()));
      await tester.pumpAndSettle();
      expect(find.byType(BuyListConditionSettingsPage), findsOneWidget);

      await tester.pumpWidget(wrapWithApp(const PurchaseDecisionSettingsPage()));
      await tester.pumpAndSettle();
      expect(find.byType(PurchaseDecisionSettingsPage), findsOneWidget);
    });
  });
}
