import 'package:oouchi_stock/i18n/app_localizations.dart';

/// @brief セール情報画面専用のローカライズ拡張
///
/// セール情報一覧・詳細画面で使用する固定表示文字列を提供する
extension SaleLocExt on AppLocalizations {
  /// @brief セール期間の表示文字列を生成する
  /// @param period セール期間の文字列
  /// @return 整形されたセール期間ラベル
  String salePeriod(String period) => '期間: $period';

  /// @brief 在庫数の表示文字列を生成する
  /// @param count 現在の在庫数
  /// @return 整形された在庫数ラベル
  String stockInfo(int count) => '在庫 $count個';

  /// @brief 買い物リスト追加ボタンのラベルを取得する
  /// @return ボタン表示文字列
  String addToList() => '買い物リストに追加';

  /// @brief セール画面のタイトルを取得する
  /// @return 画面タイトル文字列
  String saleListTitle() => '買い得リスト';

  /// @brief セール通知スイッチ等のラベルを取得する
  /// @return セール通知ラベル文字列
  String saleNotify() => 'セール通知';

  /// @brief 終了日が近い順ソートのラベルを取得する
  /// @return ソート選択肢文字列
  String sortEndDate() => '終了日が近い順';

  /// @brief 割引率順ソートのラベルを取得する
  /// @return ソート選択肢文字列
  String sortDiscount() => '割引率順';

  /// @brief おすすめ順ソートのラベルを取得する
  /// @return ソート選択肢文字列
  String sortRecommend() => 'おすすめ順';
}
