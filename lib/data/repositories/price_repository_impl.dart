import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:oouchi_stock/core/utils/date_time_parser.dart';
import 'package:oouchi_stock/core/utils/firestore_refs.dart';

import 'package:oouchi_stock/domain/entities/price_info.dart';
import 'package:oouchi_stock/domain/repositories/price_repository.dart';

/// Firestore を利用した価格情報のリポジトリ実装
class PriceRepositoryImpl implements PriceRepository {
  /// デフォルトコンストラクタ
  PriceRepositoryImpl();

  @override
  /// 価格情報を追加してIDを返す
  Future<String> addPriceInfo(PriceInfo info) async {
    final doc = await userCollection('priceInfos').add({
      'inventoryId': info.inventoryId,
      'checkedAt': Timestamp.fromDate(info.checkedAt),
      'category': info.category,
      'itemType': info.itemType,
      'itemName': info.itemName,
      'count': info.count,
      'unit': info.unit,
      'volume': info.volume,
      'totalVolume': info.totalVolume,
      // 通常価格とセール価格の両方を保存
      'regularPrice': info.regularPrice,
      'salePrice': info.salePrice,
      // 旧フィールドとの互換のため price も保存
      'price': info.salePrice,
      'shop': info.shop,
      'approvalUrl': info.approvalUrl,
      'memo': info.memo,
      'unitPrice': info.unitPrice,
      // セール期限
      'expiry': Timestamp.fromDate(info.expiry),
      'createdAt': Timestamp.now(),
    });
    return doc.id;
  }

  @override
  /// 価格情報を更新する
  Future<void> updatePriceInfo(PriceInfo info) async {
    await userCollection('priceInfos').doc(info.id).update({
      'inventoryId': info.inventoryId,
      'checkedAt': Timestamp.fromDate(info.checkedAt),
      'category': info.category,
      'itemType': info.itemType,
      'itemName': info.itemName,
      'count': info.count,
      'unit': info.unit,
      'volume': info.volume,
      'totalVolume': info.totalVolume,
      'regularPrice': info.regularPrice,
      'salePrice': info.salePrice,
      'price': info.salePrice,
      'shop': info.shop,
      'approvalUrl': info.approvalUrl,
      'memo': info.memo,
      'unitPrice': info.unitPrice,
      'expiry': Timestamp.fromDate(info.expiry),
    });
  }

  @override
  /// カテゴリ別の価格情報を監視する
  Stream<List<PriceInfo>> watchByCategory(String category) {
    return userCollection('priceInfos')
        .where('category', isEqualTo: category)
        .orderBy('checkedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(_fromDoc).toList());
  }

  @override
  /// カテゴリと品種で価格情報を監視する
  Stream<List<PriceInfo>> watchByType(String category, String itemType) {
    return userCollection('priceInfos')
        .where('category', isEqualTo: category)
        .where('itemType', isEqualTo: itemType)
        .orderBy('checkedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(_fromDoc).toList());
  }

  PriceInfo _fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    final checkedAt = parseDateTime(data['checkedAt']);
    final expiry = data['expiry'] != null
        ? parseDateTime(data['expiry'])
        : checkedAt;
    return PriceInfo(
      id: doc.id,
      inventoryId: data['inventoryId'] ?? '',
      checkedAt: checkedAt,
      category: data['category'] ?? '',
      itemType: data['itemType'] ?? '',
      itemName: data['itemName'] ?? '',
      count: (data['count'] ?? 0).toDouble(),
      unit: data['unit'] ?? '',
      volume: (data['volume'] ?? 0).toDouble(),
      totalVolume: (data['totalVolume'] ?? 0).toDouble(),
      regularPrice: (data['regularPrice'] ?? 0).toDouble(),
      salePrice: (data['salePrice'] ?? data['price'] ?? 0).toDouble(),
      shop: data['shop'] ?? '',
      approvalUrl: data['approvalUrl'] ?? '',
      memo: data['memo'] ?? '',
      unitPrice: (data['unitPrice'] ?? 0).toDouble(),
      // ドキュメントに存在しない場合は checkedAt を使用
      expiry: expiry,
    );
  }

  @override
  /// 価格情報を削除する
  Future<void> deletePriceInfo(String id) async {
    try {
      await userCollection('priceInfos').doc(id).delete();
    } catch (e, s) {
      log('deletePriceInfo failed', error: e, stackTrace: s);
      rethrow;
    }
  }

  @override
  /// 在庫IDに紐づくセール情報を削除する
  Future<void> deleteByInventoryId(String inventoryId) async {
    try {
      final snapshot = await userCollection('priceInfos')
          .where('inventoryId', isEqualTo: inventoryId)
          .get();
      if (snapshot.docs.isEmpty) return;
      final batch = FirebaseFirestore.instance.batch();
      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    } catch (e, s) {
      log('deleteByInventoryId failed', error: e, stackTrace: s);
      rethrow;
    }
  }
}
