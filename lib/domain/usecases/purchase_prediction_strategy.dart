// 購入予測を計算するユースケース群
import 'package:oouchi_stock/domain/entities/history_entry.dart';

/// @brief 購入予測日計算ストラテジー基底クラス
///
/// 履歴データと現在残量から次回購入予測日を算出するためのアルゴリズムを抽象化する
abstract class PurchasePredictionStrategy {
  /// @brief 指定時点での履歴と残量から予測購入日を計算する（予測画面・在庫詳細表示時）
  /// @param now 基準となる現在日時
  /// @param history 過去の在庫変更履歴リスト
  /// @param quantity 現在の在庫残量
  /// @return 予測される購入日時
  DateTime predict(DateTime now, List<HistoryEntry> history, double quantity);
}

/// @brief 固定1週間後予測ダミーストラテジー
///
/// 履歴や残量に関わらず、常に現在日時から7日後を返す簡易・テスト用ストラテジー
class DummyPredictionStrategy implements PurchasePredictionStrategy {
  /// @brief コンストラクタ
  const DummyPredictionStrategy();

  /// @brief 現在日時から固定で7日後の日時を返す
  /// @param now 基準となる現在日時
  /// @param history 過去の在庫変更履歴リスト（未使用）
  /// @param quantity 現在の在庫残量（未使用）
  /// @return 7日後の日時
  @override
  DateTime predict(DateTime now, List<HistoryEntry> history, double quantity) {
    return now.add(const Duration(days: 7));
  }
}

/// @brief 月間消費量ベース購入予測ストラテジー
///
/// 直近30日間の消費履歴から1か月あたりの消費量を算出し、現在の残量から購入予測日を計算するストラテジー
class MonthlyConsumptionStrategy implements PurchasePredictionStrategy {
  /// @brief コンストラクタ
  const MonthlyConsumptionStrategy();

  /// @brief 直近30日間の消費量をもとに予測購入日を計算する
  /// @param now 基準となる現在日時
  /// @param history 過去の在庫変更履歴リスト
  /// @param quantity 現在の在庫残量
  /// @return 予測される購入日時（消費履歴がない場合は now を返す）
  @override
  DateTime predict(DateTime now, List<HistoryEntry> history, double quantity) {
    final monthAgo = now.subtract(const Duration(days: 30));
    double used = 0;
    for (final h in history) {
      if (h.type == 'used' && h.timestamp.isAfter(monthAgo)) {
        used += h.quantity;
      }
    }
    if (used == 0) return now;
    final months = quantity / used;
    return now.add(Duration(days: (months * 30).ceil()));
  }
}
