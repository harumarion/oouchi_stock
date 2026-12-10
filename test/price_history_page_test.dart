import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oouchi_stock/core/di/repository_factory.dart';
import 'package:oouchi_stock/domain/entities/price_info.dart';
import 'package:oouchi_stock/domain/repositories/price_repository.dart';
import 'package:oouchi_stock/domain/usecases/delete_price_info.dart';
import 'package:oouchi_stock/domain/usecases/watch_price_by_type.dart';
import 'package:oouchi_stock/presentation/pages/price_history_page.dart';
import 'package:oouchi_stock/presentation/viewmodels/price_history_viewmodel.dart';
import 'test_helpers.dart';

void main() {
  tearDown(() => RepositoryFactory.instance.resetForTest());

  testWidgets('PriceHistoryPage が表示される', (WidgetTester tester) async {
    setupCleanArchitectureTest();
    await tester.pumpWidget(wrapWithApp(
      PriceHistoryPage(
        category: '日用品',
        itemType: '洗剤',
        itemName: 'テスト商品',
      ),
    ));
    expect(find.byType(AppBar), findsOneWidget);
  });

  testWidgets('行の文字サイズが18', (WidgetTester tester) async {
    setupCleanArchitectureTest();
    final repo = _FakeRepository();
    await tester.pumpWidget(wrapWithApp(
      PriceHistoryPage(
        category: '日用品',
        itemType: '洗剤',
        watch: WatchPriceByType(repo),
        deleter: DeletePriceInfo(repo),
      ),
    ));
    await tester.pump();
    // セール情報履歴画面のテキストスタイル確認
    final context = tester.element(find.text('テスト商品'));
    final text = tester.widget<Text>(find.text('テスト商品'));
    // テーマ定義からフォントサイズを取得し比較する
    final expected = Theme.of(context).textTheme.bodyLarge?.fontSize;
    expect(text.style?.fontSize, expected);
  });

  testWidgets('外部 ViewModel を注入できる', (WidgetTester tester) async {
    setupCleanArchitectureTest();
    final vm = _FakeViewModel(Stream.value([
      PriceInfo(
        id: '1',
        inventoryId: '1',
        checkedAt: DateTime(2023, 1, 1),
        category: 'c',
        itemType: 't',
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
        expiry: DateTime(2023, 1, 2),
      )
    ]));
    await tester.pumpWidget(wrapWithApp(
      PriceHistoryPage(
        category: 'c',
        itemType: 't',
        viewModel: vm,
      ),
    ));
    await tester.pump();
    expect(find.text('テスト商品'), findsOneWidget);
  });
}

class _FakeRepository implements PriceRepository {
  @override
  Future<String> addPriceInfo(PriceInfo info) async => '';

  @override
  Stream<List<PriceInfo>> watchByCategory(String category) => const Stream.empty();

  @override
  Stream<List<PriceInfo>> watchByType(String category, String itemType) =>
      Stream.value([
        PriceInfo(
          id: '1',
          inventoryId: '1',
          checkedAt: DateTime(2023, 1, 1),
          category: category,
          itemType: itemType,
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
          expiry: DateTime(2023, 1, 2),
        )
      ]);

  @override
  Future<void> updatePriceInfo(PriceInfo info) async {}

  @override
  Future<void> deletePriceInfo(String id) async {}

  @override
  Future<void> deleteByInventoryId(String inventoryId) async {}
}

class _FakeViewModel extends PriceHistoryViewModel {
  final Stream<List<PriceInfo>> _stream;
  _FakeViewModel(this._stream)
      : super(category: 'c', itemType: 't', watch: WatchPriceByType(_FakeRepository()), deleter: DeletePriceInfo(_FakeRepository()));

  @override
  Stream<List<PriceInfo>> stream() => _stream;
}
