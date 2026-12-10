import 'package:oouchi_stock/domain/repositories/ad_config_repository.dart';

/// @brief 広告表示設定読み込みユースケース
///
/// 設定画面や広告表示制御時に、広告を表示するかどうかの設定値をリポジトリから読み込む責務を持つ
class LoadAdEnabled {
  /// repository: 広告設定の読み込みに利用するリポジトリ
  final AdConfigRepository repository;

  /// @brief コンストラクタ
  /// @param repository 広告設定リポジトリ
  LoadAdEnabled(this.repository);

  /// @brief 広告表示設定を取得する（アプリ起動時・設定画面表示時）
  /// @return true の場合は広告を表示する
  Future<bool> call() => repository.loadEnabled();
}
