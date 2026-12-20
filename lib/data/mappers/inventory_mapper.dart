import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:oouchi_stock/domain/entities/history_entry.dart';
import 'package:oouchi_stock/domain/entities/inventory.dart';
import 'package:oouchi_stock/core/utils/date_time_parser.dart';

/// @brief 在庫マッパー（InventoryMapper）
///
/// Firestoreのドキュメントデータをドメイン層の在庫エンティティおよび履歴エンティティへ変換するマッパー。
class InventoryMapper {
  /// @brief 定数コンストラクタ
  const InventoryMapper();

  /// @brief Firestoreのクエリドキュメントから在庫エンティティを生成する（一覧取得・監視時）
  /// @param doc Firestoreのクエリドキュメントスナップショット
  /// @return 変換後の在庫エンティティ
  Inventory fromQueryDocument(
      QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    return _mapInventory(doc.id, doc.data());
  }

  /// @brief Firestoreの単一ドキュメントから在庫エンティティを生成する（在庫詳細画面で個別監視時）
  /// @param doc Firestoreのドキュメントスナップショット
  /// @return 変換後の在庫エンティティ（データが存在しない場合はnull）
  Inventory? fromDocument(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    if (data == null) {
      return null;
    }
    return _mapInventory(doc.id, data);
  }

  /// @brief Firestoreの履歴ドキュメントから履歴エンティティを生成する（在庫詳細画面の履歴タブ表示時）
  /// @param doc 履歴サブコレクションのクエリドキュメントスナップショット
  /// @return 変換後の履歴エンティティ
  HistoryEntry fromHistoryDocument(
      QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    final timestamp = data['timestamp'];
    return HistoryEntry(
      data['type'] ?? '',
      (data['quantity'] ?? 0).toDouble(),
      timestamp is Timestamp ? timestamp.toDate() : DateTime.now(),
      before: (data['before'] ?? 0).toDouble(),
      after: (data['after'] ?? 0).toDouble(),
      diff: (data['diff'] ?? 0).toDouble(),
    );
  }

  /// @brief FirestoreのMapデータから在庫エンティティを生成する内部処理
  /// @param id ドキュメントID
  /// @param data FirestoreドキュメントのフィールドMap
  /// @return 生成された在庫エンティティ
  Inventory _mapInventory(String id, Map<String, dynamic> data) {
    return Inventory(
      id: id,
      itemName: data['itemName'] ?? '',
      category: data['category'] ?? '',
      itemType: data['itemType'] ?? '',
      quantity: (data['quantity'] ?? 0).toDouble(),
      volume: (data['volume'] ?? 0).toDouble(),
      totalVolume: (data['totalVolume'] ?? 0).toDouble(),
      unit: data['unit'] ?? '',
      note: data['note'] ?? '',
      monthlyConsumption: (data['monthlyConsumption'] ?? 0).toDouble(),
      createdAt: parseDateTime(data['createdAt']),
    );
  }
}
