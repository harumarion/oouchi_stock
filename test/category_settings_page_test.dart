import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oouchi_stock/core/di/repository_factory.dart';
import 'package:oouchi_stock/domain/entities/category.dart';
import 'package:oouchi_stock/presentation/pages/category_settings_page.dart';
import 'test_helpers.dart';

void main() {
  tearDown(() => RepositoryFactory.instance.resetForTest());

  testWidgets('ドラッグで並び替えができる', (WidgetTester tester) async {
    final categories = [
      Category(id: 1, name: 'A', createdAt: DateTime.now()),
      Category(id: 2, name: 'B', createdAt: DateTime.now()),
    ];
    setupCleanArchitectureTest(
      categoryRepository: FakeCategoryRepository(categories),
    );
    List<Category>? changed;
    await tester.pumpWidget(
      wrapWithApp(
        CategorySettingsPage(
          initial: categories,
          onChanged: (v) => changed = v,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final firstHandle = find.byType(ReorderableDragStartListener).first;
    final center = tester.getCenter(firstHandle);
    await tester.dragFrom(center, const Offset(0, 120));
    await tester.pumpAndSettle();

    expect(changed?.map((e) => e.id).toList(), [2, 1]);
  });
}
