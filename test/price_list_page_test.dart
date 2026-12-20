import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oouchi_stock/core/di/repository_factory.dart';
import 'package:oouchi_stock/domain/entities/category.dart';
import 'package:oouchi_stock/domain/entities/price_info.dart';
import 'package:oouchi_stock/domain/repositories/price_repository.dart';
import 'package:oouchi_stock/domain/usecases/watch_price_by_category.dart';
import 'package:oouchi_stock/presentation/pages/price_detail_page.dart';
import 'package:oouchi_stock/presentation/pages/price_list_page.dart';
import 'package:oouchi_stock/presentation/viewmodels/price_category_list_viewmodel.dart';
import 'package:oouchi_stock/presentation/widgets/card_menu_button.dart';
import 'test_helpers.dart';

void main() {
  tearDown(() => RepositoryFactory.instance.resetForTest());

  testWidgets('カテゴリがない場合はメッセージと追加ボタンを表示', (WidgetTester tester) async {
    setupCleanArchitectureTest();
    await tester.pumpWidget(wrapWithApp(const PriceListPage()));
    await tester.pumpAndSettle();
    expect(find.text('カテゴリが登録されていません'), findsOneWidget);
    expect(find.byType(ElevatedButton), findsOneWidget);
  });

  testWidgets('設定メニューが表示される', (WidgetTester tester) async {
    setupCleanArchitectureTest(
      categoryRepository: FakeCategoryRepository([
        Category(id: 1, name: '日用品', createdAt: DateTime.now()),
      ]),
    );
    await tester.pumpWidget(wrapWithApp(const PriceListPage()));
    await tester.pumpAndSettle();
    expect(find.byType(Switch), findsWidgets);
  });

  testWidgets('PriceCategoryList がカードで表示される', (WidgetTester tester) async {
    setupCleanArchitectureTest();
    final repo = _FakeRepository('テスト商品');
    await tester.pumpWidget(wrapWithApp(
      Scaffold(
        body: PriceCategoryList(
          category: '日用品',
          viewModel: PriceCategoryListViewModel(
            category: '日用品',
            watch: WatchPriceByCategory(repo),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(Card), findsWidgets);
  });

  testWidgets('同じ品種が複数登録されても全て表示される',
      (WidgetTester tester) async {
    setupCleanArchitectureTest();
    final repo = _FakeRepository('テスト商品', count: 2);
    await tester.pumpWidget(wrapWithApp(
      Scaffold(
        body: PriceCategoryList(
          category: '日用品',
          viewModel: PriceCategoryListViewModel(
            category: '日用品',
            watch: WatchPriceByCategory(repo),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(Card), findsNWidgets(2));
  });

  testWidgets('カードタップで詳細画面へ遷移', (WidgetTester tester) async {
    setupCleanArchitectureTest();
    final repo = _FakeRepository('テスト商品');
    await tester.pumpWidget(wrapWithApp(
      Scaffold(
        body: PriceCategoryList(
          category: '日用品',
          viewModel: PriceCategoryListViewModel(
            category: '日用品',
            watch: WatchPriceByCategory(repo),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    await tester.tap(
      find
          .descendant(
            of: find.byType(Card).first,
            matching: find.byType(InkWell),
          )
          .first,
    );
    await tester.pumpAndSettle();
    expect(find.byType(PriceDetailPage), findsOneWidget);
  });

  testWidgets('カードをスワイプして削除できる', (WidgetTester tester) async {
    setupCleanArchitectureTest();
    final repo = _FakeRepository('テスト商品');
    await tester.pumpWidget(wrapWithApp(
      Scaffold(
        body: PriceCategoryList(
          category: '日用品',
          viewModel: PriceCategoryListViewModel(
            category: '日用品',
            watch: WatchPriceByCategory(repo),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(Dismissible), findsWidgets);
  });

  testWidgets('メニューボタンが右側に配置される', (WidgetTester tester) async {
    setupCleanArchitectureTest();
    final repo = _FakeRepository('テスト商品');
    await tester.pumpWidget(wrapWithApp(
      Scaffold(
        body: PriceCategoryList(
          category: '日用品',
          viewModel: PriceCategoryListViewModel(
            category: '日用品',
            watch: WatchPriceByCategory(repo),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    final rowFinder =
        find.descendant(of: find.byType(Card).first, matching: find.byType(Row));
    final row = tester.widget<Row>(rowFinder.first);
    expect(row.children.last.runtimeType, CardMenuButton);
  });

  testWidgets('メニューに買い物リスト追加のみ表示', (WidgetTester tester) async {
    setupCleanArchitectureTest();
    final repo = _FakeRepository('テスト商品');
    await tester.pumpWidget(wrapWithApp(
      Scaffold(
        body: PriceCategoryList(
          category: '日用品',
          viewModel: PriceCategoryListViewModel(
            category: '日用品',
            watch: WatchPriceByCategory(repo),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    expect(find.text('買い物リストへ追加'), findsOneWidget);
    expect(find.byType(ListTile), findsOneWidget);
  });

  testWidgets('価格情報が1行表示され単価が次行に表示される',
      (WidgetTester tester) async {
    setupCleanArchitectureTest();
    final repo = _FakeRepository('テスト商品');
    await tester.pumpWidget(wrapWithApp(
      Scaffold(
        body: PriceCategoryList(
          category: '日用品',
          viewModel: PriceCategoryListViewModel(
            category: '日用品',
            watch: WatchPriceByCategory(repo),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('通常価格: 200 セール価格: 150 差額: -50'), findsOneWidget);
    expect(find.text('単価: 150.00'), findsOneWidget);
  });

  testWidgets('カテゴリ変更でリストが更新される', (WidgetTester tester) async {
    setupCleanArchitectureTest();
    final repoA = _FakeRepository('商品A');
    final repoB = _FakeRepository('商品B');
    await tester.pumpWidget(wrapWithApp(
      Scaffold(
        body: PriceCategoryList(
          key: const ValueKey('A'),
          category: 'A',
          viewModel: PriceCategoryListViewModel(
            category: 'A',
            watch: WatchPriceByCategory(repoA),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.textContaining('商品A'), findsOneWidget);

    await tester.pumpWidget(wrapWithApp(
      Scaffold(
        body: PriceCategoryList(
          key: const ValueKey('B'),
          category: 'B',
          viewModel: PriceCategoryListViewModel(
            category: 'B',
            watch: WatchPriceByCategory(repoB),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.textContaining('商品B'), findsOneWidget);
  });

  testWidgets('検索バーとリストの横幅が一致する', (WidgetTester tester) async {
    setupCleanArchitectureTest();
    final repo = _FakeRepository('テスト商品');
    await tester.pumpWidget(wrapWithApp(
      Scaffold(
        body: PriceCategoryList(
          category: '日用品',
          viewModel: PriceCategoryListViewModel(
            category: '日用品',
            watch: WatchPriceByCategory(repo),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    final listView = tester.widget<ListView>(find.byType(ListView));
    expect(listView.padding, const EdgeInsets.fromLTRB(16, 16, 16, 96));
  });
}

class _FakeRepository implements PriceRepository {
  _FakeRepository(this.itemName, {this.count = 1});
  final String itemName;
  final int count;

  @override
  Future<String> addPriceInfo(PriceInfo info) async => '';

  @override
  Stream<List<PriceInfo>> watchByCategory(String category) => Stream.value(
        List.generate(
          count,
          (i) => PriceInfo(
            id: '${i + 1}',
            inventoryId: '${i + 1}',
            checkedAt: DateTime.now(),
            category: category,
            itemType: '洗剤',
            itemName: i == 0 ? itemName : '$itemName ${i + 1}',
            count: 1,
            unit: '個',
            volume: 1,
            totalVolume: 1,
            regularPrice: 200,
            salePrice: 150,
            shop: '店',
            approvalUrl: '',
            memo: '',
            unitPrice: 150,
            expiry: DateTime.now().add(const Duration(days: 1)),
          ),
        ),
      );

  @override
  Stream<List<PriceInfo>> watchByType(String category, String itemType) =>
      const Stream.empty();

  @override
  Future<void> updatePriceInfo(PriceInfo info) async {}

  @override
  Future<void> deletePriceInfo(String id) async {}

  @override
  Future<void> deleteByInventoryId(String inventoryId) async {}
}
