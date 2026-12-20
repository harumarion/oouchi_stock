import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oouchi_stock/core/di/repository_factory.dart';
import 'package:oouchi_stock/domain/entities/category.dart';
import 'package:oouchi_stock/presentation/pages/add_inventory_page.dart';
import 'test_helpers.dart';

void main() {
  tearDown(() => RepositoryFactory.instance.resetForTest());

  // 加減ボタンを押した際に個数が変化するかを確認するテスト
  testWidgets('個数の増減テスト', (WidgetTester tester) async {
    setupCleanArchitectureTest();
    // AddInventoryPage を wrapWithApp でラップして表示
    await tester.pumpWidget(
      wrapWithApp(
        AddInventoryPage(
          categories: [Category(id: 1, name: '日用品', createdAt: DateTime.now())],
        ),
      ),
    );

    await tester.pumpAndSettle();
    // 初期状態では数量 0 が表示されているはず
    expect(find.text('0'), findsOneWidget);

    // プラスボタンをタップして 1、もう一度タップして 2 になるか確認
    await tester.tap(find.widgetWithIcon(IconButton, Icons.add));
    await tester.pump();
    expect(find.text('1'), findsOneWidget);
    await tester.tap(find.widgetWithIcon(IconButton, Icons.add));
    await tester.pump();
    expect(find.text('2'), findsOneWidget);

    // マイナスボタンをタップして 1 に戻るか確認
    await tester.tap(find.widgetWithIcon(IconButton, Icons.remove));
    await tester.pump();
    expect(find.text('1'), findsOneWidget);

    // さらにマイナスで 0 になるか確認
    await tester.tap(find.widgetWithIcon(IconButton, Icons.remove));
    await tester.pump();
    expect(find.text('0'), findsOneWidget);
  });

  testWidgets('設定メニューが表示される', (WidgetTester tester) async {
    setupCleanArchitectureTest();
    await tester.pumpWidget(
      wrapWithApp(
        AddInventoryPage(
          categories: [Category(id: 1, name: '日用品', createdAt: DateTime.now())],
        ),
      ),
    );
    await tester.pump();
    expect(find.byIcon(Icons.more_vert), findsOneWidget);
  });

  testWidgets('カテゴリがない場合はメッセージと追加ボタンを表示', (WidgetTester tester) async {
    setupCleanArchitectureTest();
    await tester.pumpWidget(wrapWithApp(const AddInventoryPage()));
    await tester.pump();
    expect(find.text('カテゴリが登録されていません'), findsOneWidget);
    expect(find.byType(ElevatedButton), findsOneWidget);
    expect(find.text('カテゴリを追加'), findsOneWidget);
  });

  testWidgets('容量入力で総容量が更新される', (WidgetTester tester) async {
    setupCleanArchitectureTest();
    await tester.pumpWidget(
      wrapWithApp(
        AddInventoryPage(
          categories: [Category(id: 1, name: '日用品', createdAt: DateTime.now())],
        ),
      ),
    );
    await tester.pumpAndSettle();

    // まず数量を 1 にする
    await tester.tap(find.widgetWithIcon(IconButton, Icons.add));
    await tester.pump();

    // 容量入力欄は2番目の TextFormField
    await tester.tap(find.byType(TextFormField).at(1));
    await tester.pumpAndSettle();
    // テキストフィールドに2を入力
    await tester.enterText(find.byType(TextFormField).at(1), '2');
    await tester.pumpAndSettle();

    // 値の後ろに単位を表示した総容量を確認（小数第2位まで表示）
    expect(find.text('総容量: 2.00個'), findsOneWidget);
  });

  testWidgets('品種リストに無い初期値は自動で先頭に変更される',
      (WidgetTester tester) async {
    setupCleanArchitectureTest();
    await tester.pumpWidget(
      wrapWithApp(
        AddInventoryPage(
          categories: [Category(id: 1, name: '日用品', createdAt: DateTime.now())],
        ),
      ),
    );
    await tester.pump();
    final dropdown = tester.widget<DropdownButtonFormField<String>>(
        find.byType(DropdownButtonFormField<String>).first);
    expect(dropdown.initialValue, 'その他');
  });

  // Navigator.canPop が false の場合でも画面が消えないことを確認するテスト
  testWidgets('保存後も画面が残る', (WidgetTester tester) async {
    setupCleanArchitectureTest();
    await tester.pumpWidget(
      wrapWithApp(
        AddInventoryPage(
          categories: [Category(id: 1, name: '日用品', createdAt: DateTime.now())],
        ),
      ),
    );

    await tester.pumpAndSettle();

    // 商品名と容量を入力してフォームを有効にする
    await tester.enterText(find.byType(TextFormField).at(0), 'シャンプー');
    await tester.enterText(find.byType(TextFormField).at(1), '1');
    // 保存ボタンが見える位置までスクロールしてタップ
    final saveBtn = find.text('保存');
    await tester.scrollUntilVisible(
      saveBtn,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();

    // Navigator.pop が呼ばれないため画面は残っているはず
    expect(find.byType(AddInventoryPage), findsOneWidget);
  });
}
