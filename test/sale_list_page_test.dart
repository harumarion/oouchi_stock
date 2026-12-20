import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oouchi_stock/presentation/pages/sale_list_page.dart';
import 'package:oouchi_stock/presentation/widgets/sale_item_card.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'test_helpers.dart';

void main() {
  testWidgets('SaleListPage 初期表示', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(wrapWithApp(const SaleListPage()));
    await tester.pumpAndSettle();
    expect(find.byType(AppBar), findsOneWidget);
    expect(find.byType(SearchBar), findsOneWidget);
    expect(find.byType(SaleItemCard), findsNothing);
    expect(find.byTooltip('セール通知'), findsOneWidget);
    expect(find.byIcon(Icons.sort), findsOneWidget);
  });
}
