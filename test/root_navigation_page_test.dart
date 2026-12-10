import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oouchi_stock/core/di/repository_factory.dart';
import 'package:oouchi_stock/presentation/pages/root_navigation_page.dart';
import 'test_helpers.dart';

void main() {
  tearDown(() => RepositoryFactory.instance.resetForTest());

  testWidgets('下部メニューが4個表示される', (WidgetTester tester) async {
    setupCleanArchitectureTest();
    await tester.pumpWidget(wrapWithApp(const RootNavigationPage()));
    await tester.pump();
    expect(find.byType(BottomNavigationBar), findsOneWidget);
    final bar =
        tester.widget<BottomNavigationBar>(find.byType(BottomNavigationBar));
    expect(bar.items.length, 4);
    expect(bar.items.last.label, 'セール情報');
  });

  testWidgets('アイコンサイズが36で設定されている', (WidgetTester tester) async {
    setupCleanArchitectureTest();
    await tester.pumpWidget(wrapWithApp(const RootNavigationPage()));
    await tester.pump();
    final icon = tester.widget<Icon>(find.byIcon(Icons.list_alt));
    expect(icon.size, 36);
  });
}
