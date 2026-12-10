import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:oouchi_stock/domain/entities/category.dart';
import 'package:oouchi_stock/domain/repositories/category_repository.dart';
import 'package:oouchi_stock/core/utils/date_time_parser.dart';
import 'package:oouchi_stock/core/utils/firestore_refs.dart';

/// @brief カテゴリリポジトリ実装（CategoryRepositoryImpl）
///
/// Firestore でカテゴリ情報を保存・取得・監視・更新・削除するリポジトリ実装。
class CategoryRepositoryImpl implements CategoryRepository {
  /// @brief Firestoreのドキュメントからカテゴリエンティティを生成する内部処理
  /// @param doc Firestoreのクエリドキュメントスナップショット
  /// @return 変換後のカテゴリエンティティ
  Category _fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    return Category(
      id: data['id'] ?? 0,
      name: data['name'] ?? '',
      createdAt: parseDateTime(data['createdAt']),
      color: data['color'],
    );
  }

  /// @brief カテゴリ一覧の変更を監視する（カテゴリ設定画面・在庫一覧画面表示時）
  /// @return カテゴリリストを流すストリーム（未認証時は空リスト）
  @override
  Stream<List<Category>> watchCategories() {
    final col = userCollectionOrNull('categories');
    if (col == null) return Stream.value([]);
    return col
        .orderBy('createdAt')
        .snapshots()
        .map((snapshot) => snapshot.docs.map(_fromDoc).toList());
  }

  /// @brief カテゴリ一覧を一度だけ取得する（画面初期読み込み時）
  /// @return カテゴリのリスト（未取得・エラー時は空リスト）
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

  /// @brief 新しいカテゴリを追加する（カテゴリ設定画面で追加ボタン押下時）
  /// @param category 追加するカテゴリエンティティ
  /// @return 作成されたFirestoreドキュメントのID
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

  /// @brief 既存のカテゴリ情報を更新する（カテゴリ設定画面で編集保存時）
  /// @param category 更新後のカテゴリエンティティ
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

  /// @brief 指定IDのカテゴリを削除する（カテゴリ設定画面で削除操作時）
  /// @param categoryId 削除対象のカテゴリID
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
