import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oouchi_stock/core/di/repository_factory.dart';
import 'package:oouchi_stock/domain/entities/category.dart';
import 'package:oouchi_stock/domain/entities/item_type.dart';
import 'package:oouchi_stock/presentation/pages/item_type_settings_page.dart';
import 'test_helpers.dart';

void main() {
  tearDown(() => RepositoryFactory.instance.resetForTest());

  testWidgets('ItemTypeSettingsPage が表示される', (WidgetTester tester) async {
    final now = DateTime.now();
    final cat = Category(id: 1, name: '日用品', createdAt: now);
    setupCleanArchitectureTest(
      itemTypeRepository: FakeItemTypeRepository([
        ItemType(id: 1, category: '日用品', name: '洗剤', createdAt: now),
      ]),
    );
    await tester.pumpWidget(
      wrapWithApp(ItemTypeSettingsPage(categories: [cat])),
    );
    await tester.pumpAndSettle();
    expect(find.byType(TabBar), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
