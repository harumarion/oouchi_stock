import 'package:flutter/material.dart';
import 'package:oouchi_stock/domain/entities/price_info.dart';

/// @brief セール詳細情報画面（PriceDetailPage）の状態を管理する ViewModel
///
/// 表示中のセール情報エンティティを保持し、編集画面からの戻り時に状態を更新する。
class PriceDetailViewModel extends ChangeNotifier {
  /// info: 現在画面に表示中のセール情報エンティティ
  PriceInfo info;

  /// @brief セール詳細情報画面用の ViewModel を生成する
  /// @param info 初期表示するセール情報エンティティ
  PriceDetailViewModel(this.info);

  /// @brief セール情報編集画面で保存完了後に戻った際、表示中のセール情報を更新して画面へ通知する
  /// @param newInfo 更新後のセール情報エンティティ
  void updateInfo(PriceInfo newInfo) {
    info = newInfo;
    notifyListeners();
  }
}
