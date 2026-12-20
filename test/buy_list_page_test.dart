import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oouchi_stock/core/di/repository_factory.dart';
import 'package:oouchi_stock/data/repositories/buy_list_repository_impl.dart';
import 'package:oouchi_stock/domain/entities/buy_item.dart';
import 'package:oouchi_stock/domain/entities/category.dart';
import 'package:oouchi_stock/domain/entities/history_entry.dart';
import 'package:oouchi_stock/domain/entities/inventory.dart';
import 'package:oouchi_stock/presentation/pages/buy_list_page.dart';
import 'package:oouchi_stock/presentation/viewmodels/buy_list_viewmodel.dart';
import 'package:oouchi_stock/presentation/widgets/buy_list_card.dart';
import 'test_helpers.dart';

void main() {
  tearDown(() {
    RepositoryFactory.instance.resetForTest();
    BuyListRepositoryImpl.resetForTest();
  });

  FakeInventoryRepository createFakeInvRepo({double monthlyConsumption = 0}) {
    final repo = FakeInventoryRepository([
      Inventory(
        id: 'inv1',
        itemName: 'テスト',
        category: '日用品',
        itemType: '一般',
        quantity: 1.0,
        volume: 1,
        totalVolume: 1,
        unit: '個',
        monthlyConsumption: monthlyConsumption,
        createdAt: DateTime.now(),
      ),
    ]);
    repo.histories['inv1'] = [HistoryEntry('add', 1.0, DateTime.now())];
    return repo;
  }

  testWidgets('BuyListPage 追加入力欄表示', (WidgetTester tester) async {
    setupCleanArchitectureTest(inventoryRepository: createFakeInvRepo());
    final categories = [Category(id: 1, name: '日用品', createdAt: DateTime.now())];
    await tester.pumpWidget(wrapWithApp(BuyListPage(categories: categories)));
    await tester.pumpAndSettle();
    expect(find.byType(SearchBar), findsOneWidget);
  });

  testWidgets('設定メニューボタンが表示される', (WidgetTester tester) async {
    setupCleanArchitectureTest(inventoryRepository: createFakeInvRepo());
    final categories = [Category(id: 1, name: 'X', createdAt: DateTime.now())];
    await tester.pumpWidget(wrapWithApp(BuyListPage(categories: categories)));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.more_vert), findsOneWidget);
  });

  testWidgets('削除時に数量入力ダイアログが表示される', (WidgetTester tester) async {
    final invRepo = createFakeInvRepo();
    setupCleanArchitectureTest(
      inventoryRepository: invRepo,
      buyListRepository: FakeBuyListRepository([
        BuyItem('テスト', '日用品', 'inv1', BuyItemReason.manual),
      ]),
    );
    final categories = [Category(id: 1, name: '日用品', createdAt: DateTime.now())];
    await tester.pumpWidget(wrapWithApp(BuyListPage(categories: categories)));
    await tester.pumpAndSettle();
    expect(find.text('テスト / 一般'), findsOneWidget);

    await tester.drag(find.text('テスト / 一般'), const Offset(500, 0));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
  });

  testWidgets('在庫数と残り日数が表示される', (WidgetTester tester) async {
    // totalVolume=1, monthlyConsumption=30/7 なら残り約7日
    final invRepo = createFakeInvRepo(monthlyConsumption: 30 / 7);
    setupCleanArchitectureTest(
      inventoryRepository: invRepo,
      buyListRepository: FakeBuyListRepository([
        BuyItem('テスト', '日用品', 'inv1', BuyItemReason.manual),
      ]),
    );
    final categories = [Category(id: 1, name: '日用品', createdAt: DateTime.now())];
    await tester.pumpWidget(wrapWithApp(
      BuyListPage(
        categories: categories,
        viewModel: BuyListViewModel(repository: invRepo),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.textContaining('残り1.0(1.0個)'), findsOneWidget);
    expect(find.textContaining('あと7日'), findsOneWidget);
  });

  testWidgets('BuyListCard ウィジェットが表示される', (WidgetTester tester) async {
    final invRepo = createFakeInvRepo();
    setupCleanArchitectureTest(
      inventoryRepository: invRepo,
      buyListRepository: FakeBuyListRepository([
        BuyItem('テスト', '日用品', 'inv1', BuyItemReason.manual),
      ]),
    );
    final categories = [Category(id: 1, name: '日用品', createdAt: DateTime.now())];
    await tester.pumpWidget(wrapWithApp(
      BuyListPage(
        categories: categories,
        viewModel: BuyListViewModel(repository: invRepo),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(BuyListCard), findsOneWidget);
  });
}
