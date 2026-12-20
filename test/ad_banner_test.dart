import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oouchi_stock/core/di/repository_factory.dart';
import 'package:oouchi_stock/presentation/widgets/ad_banner.dart';
import 'test_helpers.dart';

void main() {
  tearDown(() => RepositoryFactory.instance.resetForTest());

  // AdBanner ウィジェットが正常に構築されるか確認するテスト
  testWidgets('AdBanner 初期表示', (WidgetTester tester) async {
    setupCleanArchitectureTest(
      adConfigRepository: FakeAdConfigRepository(enabled: true),
    );
    await tester.pumpWidget(wrapWithApp(const AdBanner()));
    await tester.pump();
    expect(find.byType(AdBanner), findsOneWidget);
    final sizedBox = tester.widget<SizedBox>(
      find
          .descendant(
            of: find.byType(AdBanner),
            matching: find.byType(SizedBox),
          )
          .first,
    );
    if (Platform.isAndroid || Platform.isIOS) {
      expect(sizedBox.height, kBottomNavigationBarHeight);
    } else {
      expect(sizedBox.height, 0);
    }
  });
}
