import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oouchi_stock/domain/entities/inventory.dart';
import 'package:oouchi_stock/presentation/widgets/card_menu_button.dart';
import 'package:oouchi_stock/presentation/widgets/inventory_card.dart';
import 'test_helpers.dart';

void main() {
  Inventory createInv({
    String id = '1',
    String itemName = 'ティッシュ',
    String itemType = '消耗品',
  }) {
    return Inventory(
      id: id,
      itemName: itemName,
      category: '日用品',
      itemType: itemType,
      quantity: 1.0,
      volume: 1,
      totalVolume: 1,
      unit: '個',
      monthlyConsumption: 0,
      createdAt: DateTime.now(),
    );
  }

  testWidgets('InventoryCard 表示テスト', (WidgetTester tester) async {
    await tester.pumpWidget(wrapWithApp(
      Scaffold(
        body: InventoryCard(
          inventory: createInv(),
          updateQuantity: (_, __, ___) async {},
          stocktake: (_, __, ___, ____) async {},
        ),
      ),
    ));
    expect(find.textContaining('ティッシュ'), findsOneWidget);
  });

  testWidgets('buyOnly オプションでもメニューボタンが表示される', (WidgetTester tester) async {
    await tester.pumpWidget(wrapWithApp(
      Scaffold(
        body: InventoryCard(
          inventory: createInv(id: '2', itemName: 'シャンプー'),
          updateQuantity: (_, __, ___) async {},
          stocktake: (_, __, ___, ____) async {},
          buyOnly: true,
        ),
      ),
    ));
    expect(find.byType(CardMenuButton), findsOneWidget);
  });

  testWidgets('メニューボタンタップでボトムシート表示', (WidgetTester tester) async {
    await tester.pumpWidget(wrapWithApp(
      Scaffold(
        body: InventoryCard(
          inventory: createInv(id: '4', itemName: 'ボトムシートテスト'),
          updateQuantity: (_, __, ___) async {},
          stocktake: (_, __, ___, ____) async {},
        ),
      ),
    ));
    await tester.tap(find.byType(CardMenuButton));
    await tester.pumpAndSettle();
    expect(find.text('在庫調整'), findsOneWidget);
    expect(find.text('使用量入力'), findsOneWidget);
    expect(find.text('購入量入力'), findsOneWidget);
  });

  testWidgets('長い名前の場合にスクロール表示される', (WidgetTester tester) async {
    await tester.pumpWidget(wrapWithApp(
      Scaffold(
        body: InventoryCard(
          inventory: createInv(
            id: '3',
            itemName: 'とてもとても長い商品名が続くテストケース',
            itemType: 'ものすごく長い品種名テスト',
          ),
          updateQuantity: (_, __, ___) async {},
          stocktake: (_, __, ___, ____) async {},
        ),
      ),
    ));
    expect(find.byType(SingleChildScrollView), findsOneWidget);
  });
}
