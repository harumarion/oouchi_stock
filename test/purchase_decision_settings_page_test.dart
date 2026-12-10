import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oouchi_stock/core/di/repository_factory.dart';
import 'package:oouchi_stock/presentation/pages/purchase_decision_settings_page.dart';
import 'test_helpers.dart';

void main() {
  tearDown(() => RepositoryFactory.instance.resetForTest());

  testWidgets('PurchaseDecisionSettingsPage 表示', (tester) async {
    setupCleanArchitectureTest();
    await tester.pumpWidget(wrapWithApp(const PurchaseDecisionSettingsPage()));
    await tester.pumpAndSettle();
    expect(find.text('購入判定設定'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(3));
  });

  testWidgets('入力した値が保持される', (tester) async {
    setupCleanArchitectureTest();
    await tester.pumpWidget(wrapWithApp(const PurchaseDecisionSettingsPage()));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), '5');
    await tester.enterText(find.byType(TextFormField).at(1), '7');
    await tester.enterText(find.byType(TextFormField).at(2), '15');
    await tester.pump();
    expect(find.widgetWithText(TextFormField, '5'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, '7'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, '15'), findsOneWidget);
  });
}
