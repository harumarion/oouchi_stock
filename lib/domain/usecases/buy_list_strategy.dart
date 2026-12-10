import 'package:oouchi_stock/domain/entities/buy_list_condition_settings.dart';
import 'package:oouchi_stock/domain/entities/inventory.dart';
import 'package:oouchi_stock/domain/repositories/inventory_repository.dart';

/// @brief 在庫から残り日数を計算するヘルパー関数
/// @param inv 計算対象の在庫エンティティ
/// @return 残り日数（月間消費量が0以下の場合は9999）
int _daysLeftFromInventory(Inventory inv) {
  if (inv.monthlyConsumption <= 0) return 9999;
  return (inv.totalVolume / inv.monthlyConsumption * 30).ceil();
}

/// @brief 買い物予報抽出用ストラテジー基底クラス
///
/// 買い物予報画面で表示する在庫を抽出するための条件判定アルゴリズムを抽象化する
abstract class BuyListStrategy {
  /// @brief 条件に合致する在庫一覧を監視する（買い物予報画面表示時）
  /// @param repository 在庫データ取得元リポジトリ
  /// @return 条件に合致する在庫リストのストリーム
  Stream<List<Inventory>> watch(InventoryRepository repository);
}

/// @brief 在庫数しきい値判定ストラテジー
///
/// 在庫数が指定したしきい値以下の在庫を抽出するストラテジー実装
class ThresholdStrategy implements BuyListStrategy {
  /// threshold: 在庫数のしきい値
  final double threshold;

  /// @brief コンストラクタ
  /// @param threshold 在庫数のしきい値
  ThresholdStrategy(this.threshold);

  /// @brief しきい値以下の在庫一覧を監視する
  /// @param repository 在庫データ取得元リポジトリ
  /// @return しきい値以下の在庫リストのストリーム
  @override
  Stream<List<Inventory>> watch(InventoryRepository repository) {
    return repository.watchNeedsBuy(threshold);
  }
}

/// @brief 予測日数判定ストラテジー
///
/// 残量から算出した予測日数が指定日数以内の在庫を抽出するストラテジー実装
class PredictionDaysStrategy implements BuyListStrategy {
  /// days: 抽出対象とする予測日数の上限
  final int days;

  /// @brief コンストラクタ
  /// @param days 予測日数の上限
  PredictionDaysStrategy(this.days);

  /// @brief 予測日数が上限以内の在庫一覧を監視する
  /// @param repository 在庫データ取得元リポジトリ
  /// @return 条件に合致する在庫リストのストリーム
  @override
  Stream<List<Inventory>> watch(InventoryRepository repository) async* {
    final list = await repository.fetchAll();
    final result = <Inventory>[];
    for (final inv in list) {
      final d = _daysLeftFromInventory(inv);
      if (d <= days) {
        result.add(inv);
      }
    }
    yield result;
  }
}

/// @brief OR条件判定ストラテジー
///
/// 在庫数しきい値条件または予測日数条件のいずれかを満たす在庫を抽出するストラテジー実装
class OrStrategy implements BuyListStrategy {
  /// threshold: 在庫数のしきい値
  final double threshold;

  /// days: 予測日数の上限
  final int days;

  /// @brief コンストラクタ
  /// @param threshold 在庫数のしきい値
  /// @param days 予測日数の上限
  OrStrategy(this.threshold, this.days);

  /// @brief しきい値以下または予測日数が上限以内の在庫一覧を監視する
  /// @param repository 在庫データ取得元リポジトリ
  /// @return 条件に合致する在庫リストのストリーム
  @override
  Stream<List<Inventory>> watch(InventoryRepository repository) async* {
    final list = await repository.fetchAll();
    final result = <Inventory>[];
    for (final inv in list) {
      final d = _daysLeftFromInventory(inv);
      if (inv.quantity <= threshold || d <= days) {
        result.add(inv);
      }
    }
    yield result;
  }
}

/// @brief 設定内容に応じた買い物予報ストラテジーを生成するファクトリ関数
/// @param settings 買い物予報抽出条件の設定エンティティ
/// @return 設定種別に対応する BuyListStrategy インスタンス
BuyListStrategy createStrategy(BuyListConditionSettings settings) {
  switch (settings.type) {
    case BuyListConditionType.threshold:
      return ThresholdStrategy(settings.threshold);
    case BuyListConditionType.days:
      return PredictionDaysStrategy(settings.days);
    case BuyListConditionType.or:
      return OrStrategy(settings.threshold, settings.days);
  }
}
