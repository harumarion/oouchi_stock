import 'package:oouchi_stock/domain/repositories/ad_config_repository.dart';

/// @brief 広告表示設定保存ユースケース
///
/// 設定画面で切り替えられた広告表示の有効・無効状態をリポジトリへ永続化する責務を持つ
class SaveAdEnabled {
  /// repository: 広告設定の保存に利用するリポジトリ
  final AdConfigRepository repository;

  /// @brief コンストラクタ
  /// @param repository 広告設定リポジトリ
  SaveAdEnabled(this.repository);

  /// @brief 広告表示設定を保存する（設定画面でのスイッチ変更時）
  /// @param enabled true のとき広告を表示する設定で保存する
  Future<void> call(bool enabled) => repository.saveEnabled(enabled);
}
