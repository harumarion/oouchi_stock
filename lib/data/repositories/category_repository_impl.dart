import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:oouchi_stock/domain/entities/category.dart';
import 'package:oouchi_stock/domain/repositories/category_repository.dart';
import 'package:oouchi_stock/core/utils/date_time_parser.dart';
import 'package:oouchi_stock/core/utils/firestore_refs.dart';

/// Firestore でカテゴリを保存・取得するリポジトリ実装
class CategoryRepositoryImpl implements CategoryRepository {
  Category _fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    return Category(
      id: data['id'] ?? 0,
      name: data['name'] ?? '',
      createdAt: parseDateTime(data['createdAt']),
      color: data['color'],
    );
  }

  @override
  Stream<List<Category>> watchCategories() {
    final col = userCollectionOrNull('categories');
    if (col == null) return Stream.value([]);
    return col
        .orderBy('createdAt')
        .snapshots()
        .map((snapshot) => snapshot.docs.map(_fromDoc).toList());
  }

  @override
  Future<List<Category>> fetchCategories() async {
    try {
      final col = userCollectionOrNull('categories');
      if (col == null) return [];
      final snapshot = await col.orderBy('createdAt').get();
      if (snapshot.docs.isEmpty) return [];
      return snapshot.docs.map(_fromDoc).toList();
    } catch (e, s) {
      log('fetchCategories failed', error: e, stackTrace: s);
      return [];
    }
  }

  @override
  Future<String> addCategory(Category category) async {
    try {
      final doc = await userCollection('categories').add({
        'id': category.id,
        'name': category.name,
        'createdAt': Timestamp.fromDate(category.createdAt),
        if (category.color != null) 'color': category.color,
      });
      return doc.id;
    } catch (e, s) {
      log('addCategory failed', error: e, stackTrace: s);
      rethrow;
    }
  }

  @override
  Future<void> updateCategory(Category category) async {
    try {
      final snapshot = await userCollection('categories')
          .where('id', isEqualTo: category.id)
          .get();
      if (snapshot.docs.isEmpty) return;
      final batch = FirebaseFirestore.instance.batch();
      for (final doc in snapshot.docs) {
        batch.update(doc.reference, {
          'name': category.name,
          if (category.color != null)
            'color': category.color
          else
            'color': FieldValue.delete(),
        });
      }
      await batch.commit();
    } catch (e, s) {
      log('updateCategory failed', error: e, stackTrace: s);
      rethrow;
    }
  }

  @override
  Future<void> deleteCategory(int categoryId) async {
    try {
      final snapshot = await userCollection('categories')
          .where('id', isEqualTo: categoryId)
          .get();
      if (snapshot.docs.isEmpty) return;
      final batch = FirebaseFirestore.instance.batch();
      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    } catch (e, s) {
      log('deleteCategory failed', error: e, stackTrace: s);
      rethrow;
    }
  }
}
