import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oouchi_stock/core/di/repository_factory.dart';
import 'package:oouchi_stock/domain/entities/inventory.dart';
import 'package:oouchi_stock/domain/entities/price_info.dart';
import 'package:oouchi_stock/presentation/pages/edit_price_page.dart';
import 'test_helpers.dart';

void main() {
  tearDown(() => RepositoryFactory.instance.resetForTest());

  testWidgets('EditPricePage が表示される', (WidgetTester tester) async {
    setupCleanArchitectureTest(
      inventoryRepository: FakeInventoryRepository([
        Inventory(
          id: '1',
          itemName: 'テスト商品',
          category: '日用品',
          itemType: '洗剤',
          quantity: 1,
          volume: 1,
          totalVolume: 1,
          unit: '個',
          createdAt: DateTime.now(),
        ),
      ]),
    );
    final info = PriceInfo(
      id: '1',
      inventoryId: '1',
      checkedAt: DateTime.now(),
      category: '日用品',
      itemType: '洗剤',
      itemName: 'テスト商品',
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
      expiry: DateTime.now(),
    );
    await tester.pumpWidget(wrapWithApp(EditPricePage(info: info)));
    await tester.pumpAndSettle();
    expect(find.byType(Form), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('保存'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('保存'), findsOneWidget);
  });
}
