import 'package:flutter_test/flutter_test.dart';
import 'package:oouchi_stock/data/repositories/buy_list_repository_impl.dart';
import 'package:oouchi_stock/data/repositories/buy_prediction_repository_impl.dart';
import 'package:oouchi_stock/data/repositories/settings_repository_impl.dart';
import 'package:oouchi_stock/domain/entities/buy_item.dart';
import 'package:oouchi_stock/domain/entities/buy_list_condition_settings.dart';
import 'package:oouchi_stock/domain/entities/purchase_decision_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    BuyListRepositoryImpl.resetForTest();
  });

  group('SettingsRepositoryImpl', () {
    test('カテゴリ並び順の保存と読み込みができる', () async {
      final repo = SettingsRepositoryImpl();
      expect(await repo.loadCategoryOrder(), isEmpty);
      await repo.saveCategoryOrder([3, 1, 2]);
      expect(await repo.loadCategoryOrder(), [3, 1, 2]);
    });

    test('買い物リスト条件設定の保存・読み込みと範囲外値の安全フォールバック', () async {
      final repo = SettingsRepositoryImpl();
      const settings = BuyListConditionSettings(
        type: BuyListConditionType.or,
        threshold: 2.5,
        days: 10,
      );
      await repo.saveBuyListConditionSettings(settings);
      final loaded = await repo.loadBuyListConditionSettings();
      expect(loaded.type, BuyListConditionType.or);
      expect(loaded.threshold, 2.5);
      expect(loaded.days, 10);

      // 不正なインデックスでもクラッシュしない
      SharedPreferences.setMockInitialValues({'buy_condition_type': 99});
      final safe = await repo.loadBuyListConditionSettings();
      expect(safe.type, BuyListConditionType.or);
    });

    test('購入判定設定の保存と読み込みができる', () async {
      final repo = SettingsRepositoryImpl();
      const settings = PurchaseDecisionSettings(
        cautiousDays: 7,
        bestTimeDays: 4,
        discountPercent: 20.0,
      );
      await repo.savePurchaseDecisionSettings(settings);
      final loaded = await repo.loadPurchaseDecisionSettings();
      expect(loaded.cautiousDays, 7);
      expect(loaded.bestTimeDays, 4);
      expect(loaded.discountPercent, 20.0);
    });
  });

  group('BuyPredictionRepositoryImpl', () {
    test('watchItems で初期値が必ず流れ、追加・削除が反映される', () async {
      final repo = BuyPredictionRepositoryImpl();
      final item = BuyItem('洗剤', '日用品', 'inv-1', BuyItemReason.prediction);
      await repo.addItem(item);

      // 2回目以降の購読でも初期値が即座に取得できること
      final first = await repo.watchItems().first;
      expect(first.length, 1);
      expect(first.first.name, '洗剤');

      await repo.removeItemsByInventoryId('inv-1');
      final afterRemove = await repo.watchItems().first;
      expect(afterRemove, isEmpty);
    });
  });
}
