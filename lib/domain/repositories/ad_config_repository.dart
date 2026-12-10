/// @brief AdConfigRepository: 広告表示設定を扱うリポジトリインターフェース
///
/// 広告表示の有効・無効設定の読み込みと永続化を担当する。
abstract class AdConfigRepository {
  /// @brief 広告表示の有効・無効設定を読み込む
  /// @return 広告表示が有効な場合は true、無効な場合は false
  Future<bool> loadEnabled();

  /// @brief 広告表示の有効・無効設定を保存する
  /// @param enabled 広告表示を有効にする場合は true、無効にする場合は false
  Future<void> saveEnabled(bool enabled);
}
