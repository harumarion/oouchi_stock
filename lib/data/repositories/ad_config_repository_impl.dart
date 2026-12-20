import 'package:shared_preferences/shared_preferences.dart';
import 'package:oouchi_stock/domain/repositories/ad_config_repository.dart';

/// @brief 広告設定リポジトリ実装（AdConfigRepositoryImpl）
///
/// SharedPreferences を利用して広告表示設定の読み込みおよび保存を行うリポジトリ。
class AdConfigRepositoryImpl implements AdConfigRepository {
  /// _key: SharedPreferences に広告表示フラグを保存するキー
  static const _key = 'ads_enabled';

  /// @brief 広告表示の有効状態を読み込む（アプリ起動時や設定画面表示時）
  /// @return 広告が有効な場合は true（未設定時は既定値として true）
  @override
  Future<bool> loadEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_key) ?? true; // 既定では広告表示
  }

  /// @brief 広告表示の有効状態を保存する（設定画面で広告表示スイッチ変更時）
  /// @param enabled 保存する広告有効状態（true: 表示、false: 非表示）
  @override
  Future<void> saveEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, enabled);
  }
}
