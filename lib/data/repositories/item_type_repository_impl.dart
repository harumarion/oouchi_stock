import 'dart:developer';
import 'dart:math' show Random;

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:oouchi_stock/core/constants/default_item_types.dart';
import 'package:oouchi_stock/domain/entities/item_type.dart';
import 'package:oouchi_stock/domain/repositories/item_type_repository.dart';
import 'package:oouchi_stock/core/utils/date_time_parser.dart';
import 'package:oouchi_stock/core/utils/firestore_refs.dart';

/// @brief 品種リポジトリ実装（ItemTypeRepositoryImpl）
///
/// Firestore で品種（アイテム種別）を保存・取得・監視・更新・削除するリポジトリ実装。
class ItemTypeRepositoryImpl implements ItemTypeRepository {
  /// @brief Firestoreのドキュメントから品種エンティティを生成する内部処理
  /// @param doc Firestoreのクエリドキュメントスナップショット
  /// @return 変換後の品種エンティティ
  ItemType _fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    return ItemType(
      id: data['id'] ?? 0,
      category: data['category'] ?? '',
      name: data['name'] ?? '',
      createdAt: parseDateTime(data['createdAt']),
    );
  }

  /// @brief 品種一覧の変更を監視する（品種設定画面・在庫追加画面など）
  /// @return 品種リストを流すストリーム（未認証時は空リスト）
  @override
  Stream<List<ItemType>> watchItemTypes() {
    final col = userCollectionOrNull('itemTypes');
    if (col == null) return Stream.value([]);
    return col
        .orderBy('createdAt')
        .snapshots()
        .map((snapshot) => snapshot.docs.map(_fromDoc).toList());
  }

  /// @brief 品種一覧を一度だけ取得する（画面初期読み込み時）
  /// @return 品種のリスト（未取得・エラー時は空リスト）
  @override
  Future<List<ItemType>> fetchItemTypes() async {
    try {
      final col = userCollectionOrNull('itemTypes');
      if (col == null) return [];
      final snapshot = await col.orderBy('createdAt').get();
      if (snapshot.docs.isEmpty) return [];
      return snapshot.docs.map(_fromDoc).toList();
    } catch (e, s) {
      log('fetchItemTypes failed', error: e, stackTrace: s);
      return [];
    }
  }

  /// @brief 新しい品種を追加する（品種設定画面で追加ボタン押下時）
  /// @param itemType 追加する品種エンティティ
  /// @return 作成されたFirestoreドキュメントのID
  @override
  Future<String> addItemType(ItemType itemType) async {
    try {
      final doc = await userCollection('itemTypes').add({
        'id': itemType.id,
        'category': itemType.category,
        'name': itemType.name,
        'createdAt': Timestamp.fromDate(itemType.createdAt),
      });
      return doc.id;
    } catch (e, s) {
      log('addItemType failed', error: e, stackTrace: s);
      rethrow;
    }
  }

  /// @brief 既存の品種情報を更新する（品種設定画面で編集保存時）
  /// @param itemType 更新後の品種エンティティ
  @override
  Future<void> updateItemType(ItemType itemType) async {
    try {
      final snapshot = await userCollection('itemTypes')
          .where('id', isEqualTo: itemType.id)
          .get();
      if (snapshot.docs.isEmpty) return;
      final batch = FirebaseFirestore.instance.batch();
      for (final doc in snapshot.docs) {
        batch.update(doc.reference, {
          'name': itemType.name,
          'category': itemType.category,
        });
      }
      await batch.commit();
    } catch (e, s) {
      log('updateItemType failed', error: e, stackTrace: s);
      rethrow;
    }
  }

  /// @brief 指定IDの品種を削除する（品種設定画面で削除操作時）
  /// @param itemTypeId 削除対象の品種ID
  @override
  Future<void> deleteItemType(int itemTypeId) async {
    try {
      final snapshot = await userCollection('itemTypes')
          .where('id', isEqualTo: itemTypeId)
          .get();
      if (snapshot.docs.isEmpty) return;
      final batch = FirebaseFirestore.instance.batch();
      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    } catch (e, s) {
      log('deleteItemType failed', error: e, stackTrace: s);
      rethrow;
    }
  }

  /// @brief 品種データが未登録の場合に初期品種セットを一括登録する（初回起動時）
  @override
  Future<void> insertDefaultsIfEmpty() async {
    try {
      final col = userCollectionOrNull('itemTypes');
      if (col == null) return;
      final snapshot = await col.limit(1).get();
      if (snapshot.docs.isNotEmpty) return;
      final batch = FirebaseFirestore.instance.batch();
      final random = Random();
      final now = Timestamp.now();
      defaultItemTypes.forEach((category, list) {
        for (final name in list) {
          final doc = col.doc();
          batch.set(doc, {
            'id': random.nextInt(0xffffffff),
            'category': category,
            'name': name,
            'createdAt': now,
          });
        }
      });
      await batch.commit();
    } catch (e, s) {
      log('insertDefaultsIfEmpty failed', error: e, stackTrace: s);
    }
  }
}
