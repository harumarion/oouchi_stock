import 'package:oouchi_stock/domain/repositories/inventory_repository.dart';

/// @brief 在庫数量変更ユースケース
///
/// 在庫一覧画面や在庫詳細画面での補充・消費ボタン操作時に、在庫数量の増減および履歴記録を行う責務を持つ
class UpdateQuantity {
  /// repository: 在庫数量更新に利用するリポジトリ
  final InventoryRepository repository;

  /// @brief コンストラクタ
  /// @param repository 在庫リポジトリ
  UpdateQuantity(this.repository);

  /// @brief 指定した在庫の数量を増減させる（補充・消費操作時）
  /// @param id 対象の在庫ID
  /// @param amount 増減する数量
  /// @param type 操作種別（補充や消費など）
  Future<void> call(String id, double amount, String type) async {
    await repository.updateQuantity(id, amount, type);
  }
}
