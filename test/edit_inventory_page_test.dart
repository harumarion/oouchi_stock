import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oouchi_stock/core/di/repository_factory.dart';
import 'package:oouchi_stock/domain/entities/category.dart';
import 'package:oouchi_stock/domain/entities/inventory.dart';
import 'package:oouchi_stock/presentation/pages/edit_inventory_page.dart';
import 'test_helpers.dart';

void main() {
  tearDown(() => RepositoryFactory.instance.resetForTest());

  testWidgets('カテゴリ読み込み前はローディング表示', (WidgetTester tester) async {
    setupCleanArchitectureTest();
    final cat = Category(id: 1, name: '日用品', createdAt: DateTime.now());
    await tester.pumpWidget(wrapWithApp(
      EditInventoryPage(
        id: '1',
        itemName: 'ティッシュ',
        category: cat,
        itemType: '消耗品',
        quantity: 1,
        volume: 1,
        unit: '個',
        note: '',
      ),
    ));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('品種が無いカテゴリを選択してもエラーにならない', (WidgetTester tester) async {
    setupCleanArchitectureTest();
    final cat = Category(id: 1, name: '日用品', createdAt: DateTime.now());
    await tester.pumpWidget(wrapWithApp(
      EditInventoryPage(
        id: '1',
        itemName: 'ティッシュ',
        category: cat,
        itemType: '柔軟剤',
        quantity: 1,
        volume: 1,
        unit: '個',
        note: '',
      ),
    ));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('品種リストに無い初期値でもそのまま表示される',
      (WidgetTester tester) async {
    setupCleanArchitectureTest();
    final cat = Category(id: 1, name: '日用品', createdAt: DateTime.now());
    await tester.pumpWidget(
      wrapWithApp(
        EditInventoryPage(
          id: '1',
          itemName: 'ティッシュ',
          category: cat,
          itemType: '存在しない品種',
          quantity: 1,
          volume: 1,
          unit: '個',
          note: '',
          categories: [cat],
        ),
      ),
    );
    await tester.pump();
    final dropdown = tester.widget<DropdownButtonFormField<String>>(
        find.byType(DropdownButtonFormField<String>).first);
    expect(dropdown.initialValue, '存在しない品種');
  });

  testWidgets('容量入力欄が表示される', (WidgetTester tester) async {
    setupCleanArchitectureTest();
    final cat = Category(id: 1, name: '日用品', createdAt: DateTime.now());
    await tester.pumpWidget(
      wrapWithApp(
        EditInventoryPage(
          id: '1',
          itemName: 'ティッシュ',
          category: cat,
          itemType: '柔軟剤',
          quantity: 2,
          volume: 1.5,
          unit: '個',
          note: '',
          categories: [cat],
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(TextFormField).at(1), findsOneWidget);
  });
}
