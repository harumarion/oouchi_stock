import 'dart:async';
import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:oouchi_stock/core/utils/firestore_refs.dart';

/// @brief 在庫リモートデータソース（InventoryRemoteDataSource）
///
/// Firestoreへの在庫関連アクセスを担当するデータソース。
/// 在庫一覧画面、在庫詳細画面、在庫追加・編集画面などが利用する永続化処理を集約する。
class InventoryRemoteDataSource {
  /// @brief 定数コンストラクタ
  const InventoryRemoteDataSource();

  /// @brief Firestore上の在庫コレクション参照を取得する
  /// @return ユーザー配下の inventory コレクション参照
  CollectionReference<Map<String, dynamic>> get _collection =>
      userCollection('inventory');

  /// @brief カテゴリ別の在庫ドキュメントを監視する（在庫一覧画面表示時）
  /// @param category 監視対象のカテゴリ名
  /// @return 在庫ドキュメントリストを流すストリーム
  Stream<List<QueryDocumentSnapshot<Map<String, dynamic>>>>
      watchInventoriesByCategory(String category) {
    return _collection
        .where('category', isEqualTo: category)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs);
  }

  /// @brief 全在庫ドキュメントを取得する（買い物予報・一覧初期取得時など）
  /// @return 全在庫のクエリドキュメントリスト
  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>>
      fetchAllInventories() async {
    final snapshot = await _collection.orderBy('createdAt').get();
    return snapshot.docs;
  }

  /// @brief Firestoreに在庫を追加し、履歴も初期登録する（在庫追加画面で保存ボタン押下時）
  /// @param inventoryData Firestoreに保存する在庫フィールドのMap
  /// @param initialQuantity 初期登録時の在庫数量
  /// @return 作成された在庫ドキュメントのID
  Future<String> addInventory(
      Map<String, dynamic> inventoryData, double initialQuantity) async {
    try {
      final doc = _collection.doc();
      final batch = FirebaseFirestore.instance.batch();
      batch.set(doc, inventoryData);
      batch.set(doc.collection('history').doc(), {
        'type': 'add',
        'quantity': initialQuantity,
        'timestamp': Timestamp.now(),
      });
      await batch.commit();
      return doc.id;
    } catch (e, stackTrace) {
      log('failed to add inventory', error: e, stackTrace: stackTrace);
      rethrow;
    }
  }

  /// @brief 在庫数量を変更し履歴を記録する（在庫一覧画面での+/-ボタン押下時など）
  /// @param id 対象の在庫ドキュメントID
  /// @param amount 増減させる数量（加算は正、減算は負）
  /// @param type 履歴種別（'add' や 'used' など）
  Future<void> updateQuantity(String id, double amount, String type) async {
    final doc = _collection.doc(id);
    try {
      final snapshot = await doc.get();
      final data = snapshot.data();
      if (data == null) {
        log('inventory document not found for id=$id');
        return;
      }
      final before = (data['quantity'] ?? 0).toDouble();
      final volume = (data['volume'] ?? 0).toDouble();
      final beforeVolume = (data['totalVolume'] ?? before * volume).toDouble();
      final after = before + amount;
      final diffVolume = amount * volume;
      final afterVolume = beforeVolume + diffVolume;

      final batch = FirebaseFirestore.instance.batch();
      batch.update(doc, {
        'quantity': after,
        'totalVolume': afterVolume,
      });
      batch.set(doc.collection('history').doc(), {
        'type': type,
        'quantity': diffVolume.abs(),
        'before': beforeVolume,
        'after': afterVolume,
        'diff': diffVolume,
        'timestamp': Timestamp.now(),
      });
      await batch.commit();
      // 月次消費量の再計算はバックグラウンドで実行し、ボタン操作の応答速度を優先する
      unawaited(_recalculateMonthlyConsumption(id));
    } catch (e, stackTrace) {
      log('failed to update inventory quantity',
          error: e, stackTrace: stackTrace);
      rethrow;
    }
  }

  /// @brief 在庫情報を更新する（在庫編集画面で保存ボタン押下時）
  /// @param id 更新対象の在庫ドキュメントID
  /// @param updateData 更新フィールドを含むMap
  Future<void> updateInventory(
      String id, Map<String, dynamic> updateData) async {
    try {
      await _collection.doc(id).update(updateData);
    } catch (e, stackTrace) {
      log('failed to update inventory', error: e, stackTrace: stackTrace);
      rethrow;
    }
  }

  /// @brief 個別の在庫ドキュメントを監視する（在庫詳細画面表示時）
  /// @param id 監視対象の在庫ドキュメントID
  /// @return 単一在庫ドキュメントのスナップショットストリーム
  Stream<DocumentSnapshot<Map<String, dynamic>>> watchInventory(
      String id) {
    return _collection.doc(id).snapshots();
  }

  /// @brief 履歴ドキュメントを監視する（在庫詳細画面の履歴タブ表示時）
  /// @param id 対象の在庫ドキュメントID
  /// @return 履歴ドキュメントリストを流すストリーム
  Stream<List<QueryDocumentSnapshot<Map<String, dynamic>>>> watchHistory(
      String id) {
    return _collection
        .doc(id)
        .collection('history')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs);
  }

  /// @brief 棚卸し結果を記録する（在庫詳細画面で棚卸し実行時）
  /// @param id 対象の在庫ドキュメントID
  /// @param before 棚卸し前の数量
  /// @param after 棚卸し後の数量
  /// @param diff 数量の差分
  Future<void> stocktake(
      String id, double before, double after, double diff) async {
    final doc = _collection.doc(id);
    try {
      final snapshot = await doc.get();
      final data = snapshot.data();
      if (data == null) {
        log('inventory document not found for stocktake id=$id');
        return;
      }
      final volume = (data['volume'] ?? 0).toDouble();
      final beforeVolume = before * volume;
      final afterVolume = after * volume;
      final diffVolume = diff * volume;
      final batch = FirebaseFirestore.instance.batch();
      batch.update(doc, {
        'quantity': after,
        'totalVolume': afterVolume,
      });
      batch.set(doc.collection('history').doc(), {
        'type': 'stocktake',
        'before': beforeVolume,
        'after': afterVolume,
        'diff': diffVolume,
        'timestamp': Timestamp.now(),
      });
      await batch.commit();
      unawaited(_recalculateMonthlyConsumption(id));
    } catch (e, stackTrace) {
      log('failed to stocktake inventory', error: e, stackTrace: stackTrace);
      rethrow;
    }
  }

  /// @brief 在庫および配下の履歴を削除する（在庫詳細画面で削除ボタン押下時）
  /// @param id 削除対象の在庫ドキュメントID
  Future<void> deleteInventory(String id) async {
    final doc = _collection.doc(id);
    try {
      final history = await doc.collection('history').get();
      final batch = FirebaseFirestore.instance.batch();
      for (final record in history.docs) {
        batch.delete(record.reference);
      }
      batch.delete(doc);
      await batch.commit();
    } catch (e, stackTrace) {
      log('failed to delete inventory', error: e, stackTrace: stackTrace);
      rethrow;
    }
  }

  /// @brief 残量が閾値以下の在庫を監視する（買い物リスト画面での不足検知時）
  /// @param threshold 購入対象とみなす総容量の閾値
  /// @return 閾値以下の在庫ドキュメントリストを流すストリーム
  Stream<List<QueryDocumentSnapshot<Map<String, dynamic>>>> watchNeedsBuy(
      double threshold) {
    return _collection
        .where('totalVolume', isLessThanOrEqualTo: threshold)
        .orderBy('totalVolume')
        .snapshots()
        .map((snapshot) => snapshot.docs);
  }

  /// @brief 履歴から過去30日間の月次消費量を再計算し、在庫ドキュメントを更新する内部処理
  /// @param id 再計算対象の在庫ドキュメントID
  Future<void> _recalculateMonthlyConsumption(String id) async {
    try {
      final monthAgo = DateTime.now().subtract(const Duration(days: 30));
      final history = await _collection
          .doc(id)
          .collection('history')
          .where('timestamp',
              isGreaterThanOrEqualTo: Timestamp.fromDate(monthAgo))
          .get();
      double used = 0;
      for (final doc in history.docs) {
        final data = doc.data();
        if (data['type'] == 'used') {
          used += (data['diff'] ?? 0).abs().toDouble();
        }
      }
      await _collection.doc(id).update({'monthlyConsumption': used});
    } catch (e, stackTrace) {
      log('failed to recalculate monthly consumption',
          error: e, stackTrace: stackTrace);
    }
  }
}
