import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:oouchi_stock/domain/entities/item_type.dart';
import 'package:oouchi_stock/domain/repositories/item_type_repository.dart';
import 'package:oouchi_stock/core/utils/date_time_parser.dart';
import 'package:oouchi_stock/core/utils/firestore_refs.dart';

/// Firestore で品種を保存・取得するリポジトリ実装
class ItemTypeRepositoryImpl implements ItemTypeRepository {
  ItemType _fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    return ItemType(
      id: data['id'] ?? 0,
      category: data['category'] ?? '',
      name: data['name'] ?? '',
      createdAt: parseDateTime(data['createdAt']),
    );
  }

  @override
  Stream<List<ItemType>> watchItemTypes() {
    final col = userCollectionOrNull('itemTypes');
    if (col == null) return Stream.value([]);
    return col
        .orderBy('createdAt')
        .snapshots()
        .map((snapshot) => snapshot.docs.map(_fromDoc).toList());
  }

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
}
