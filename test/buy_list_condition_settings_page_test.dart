import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oouchi_stock/core/di/repository_factory.dart';
import 'package:oouchi_stock/domain/entities/buy_list_condition_settings.dart';
import 'package:oouchi_stock/presentation/pages/buy_list_condition_settings_page.dart';
import 'test_helpers.dart';

void main() {
  tearDown(() => RepositoryFactory.instance.resetForTest());

  testWidgets('BuyListConditionSettingsPage 表示', (tester) async {
    setupCleanArchitectureTest();
    await tester.pumpWidget(wrapWithApp(const BuyListConditionSettingsPage()));
    await tester.pumpAndSettle();
    expect(find.text('買い物予報条件設定'), findsOneWidget);
  });

  testWidgets('入力値が状態として保持される', (tester) async {
    setupCleanArchitectureTest();
    await tester.pumpWidget(wrapWithApp(const BuyListConditionSettingsPage()));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), '5');
    await tester.enterText(find.byType(TextFormField).at(1), '10');
    await tester.tap(find.byType(RadioListTile<BuyListConditionType>).at(1));
    await tester.pump();
    expect(find.widgetWithText(TextFormField, '5'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, '10'), findsOneWidget);
  });
}
