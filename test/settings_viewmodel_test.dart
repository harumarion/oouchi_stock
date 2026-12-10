import 'package:flutter_test/flutter_test.dart';
import 'package:oouchi_stock/core/di/repository_factory.dart';
import 'package:oouchi_stock/presentation/viewmodels/settings_viewmodel.dart';
import 'test_helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => RepositoryFactory.instance.resetForTest());

  test('バックアップがない場合 restore() は null を返す', () async {
    setupCleanArchitectureTest();
    final vm = SettingsViewModel();
    final result = await vm.restore();
    expect(result, isNull);
    vm.dispose();
  });
}
