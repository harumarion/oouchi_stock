import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oouchi_stock/core/di/repository_factory.dart';
import 'package:oouchi_stock/domain/entities/category.dart';
import 'package:oouchi_stock/presentation/pages/inventory_page.dart'
    show InventoryPage, InventoryList;
import 'package:oouchi_stock/presentation/widgets/category_segmented_button.dart';
import 'test_helpers.dart';

void main() {
  tearDown(() => RepositoryFactory.instance.resetForTest());

  testWidgets('InventoryPage 検索バー表示', (WidgetTester tester) async {
    setupCleanArchitectureTest();
    final categories = [Category(id: 1, name: '日用品', createdAt: DateTime.now())];
    await tester.pumpWidget(wrapWithApp(InventoryPage(categories: categories)));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsWidgets);
    expect(find.byType(CategorySegmentedButton), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.byType(DropdownButton<String>), findsNothing);
  });

  testWidgets('カテゴリがない場合はメッセージと追加ボタンを表示', (WidgetTester tester) async {
    setupCleanArchitectureTest();
    await tester.pumpWidget(wrapWithApp(const InventoryPage()));
    await tester.pumpAndSettle();
    expect(find.text('カテゴリが登録されていません'), findsOneWidget);
    expect(find.byType(ElevatedButton), findsOneWidget);
  });

  testWidgets('タイトルが左寄せになっている', (WidgetTester tester) async {
    setupCleanArchitectureTest();
    final categories = [Category(id: 1, name: 'A', createdAt: DateTime.now())];
    await tester.pumpWidget(wrapWithApp(InventoryPage(categories: categories)));
    await tester.pumpAndSettle();
    final appBar = tester.widget<AppBar>(find.byType(AppBar).first);
    expect(appBar.centerTitle, isFalse);
  });

  testWidgets('カテゴリ変更で一覧も更新される', (WidgetTester tester) async {
    setupCleanArchitectureTest();
    final categories = [
      Category(id: 1, name: 'A', createdAt: DateTime.now()),
      Category(id: 2, name: 'B', createdAt: DateTime.now()),
    ];
    await tester.pumpWidget(wrapWithApp(InventoryPage(categories: categories)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('B'));
    await tester.pumpAndSettle();
    final list = tester.widget<InventoryList>(find.byType(InventoryList));
    expect(list.category, 'B');
    final key = list.key as ValueKey<int>;
    expect(key.value, 2);
  });

  testWidgets('カテゴリ削除後も一覧を表示できる', (WidgetTester tester) async {
    setupCleanArchitectureTest();
    final categories = [
      Category(id: 1, name: 'A', createdAt: DateTime.now()),
      Category(id: 2, name: 'B', createdAt: DateTime.now()),
    ];
    await tester.pumpWidget(wrapWithApp(InventoryPage(categories: categories)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('B'));
    await tester.pumpAndSettle();
    final newCategories = [categories.first];
    await tester.pumpWidget(wrapWithApp(InventoryPage(categories: newCategories)));
    await tester.pumpAndSettle();
    expect(find.byType(InventoryList), findsOneWidget);
  });
}
