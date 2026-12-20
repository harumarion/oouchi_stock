import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oouchi_stock/core/di/repository_factory.dart';
import 'package:oouchi_stock/domain/entities/buy_item.dart';
import 'package:oouchi_stock/domain/entities/category.dart';
import 'package:oouchi_stock/presentation/pages/home_page.dart';
import 'package:oouchi_stock/presentation/widgets/category_segmented_button.dart';
import 'test_helpers.dart';

void main() {
  tearDown(() => RepositoryFactory.instance.resetForTest());

  testWidgets('HomePage でカテゴリボタンが表示される', (WidgetTester tester) async {
    setupCleanArchitectureTest(
      buyPredictionRepository: FakeBuyPredictionRepository([
        BuyItem('洗剤', '日用品', 'inv-1', BuyItemReason.prediction),
      ]),
    );
    final categories = [Category(id: 1, name: '日用品', createdAt: DateTime.now())];
    await tester.pumpWidget(wrapWithApp(HomePage(categories: categories)));
    await tester.pumpAndSettle();
    expect(find.byType(CategorySegmentedButton), findsOneWidget);
    expect(find.byType(SearchBar), findsOneWidget);
    expect(find.byType(SearchAnchor), findsNothing);
  });

  testWidgets('カテゴリがない場合はメッセージと追加ボタンを表示', (WidgetTester tester) async {
    setupCleanArchitectureTest();
    await tester.pumpWidget(wrapWithApp(const HomePage()));
    await tester.pumpAndSettle();
    expect(find.text('カテゴリが登録されていません'), findsOneWidget);
    expect(find.byType(ElevatedButton), findsOneWidget);
  });
}
