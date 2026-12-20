import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:oouchi_stock/core/utils/date_time_parser.dart';
import 'package:oouchi_stock/core/utils/firestore_refs.dart';

import 'package:oouchi_stock/domain/entities/price_info.dart';
import 'package:oouchi_stock/domain/repositories/price_repository.dart';

/// @brief 価格情報リポジトリ実装（PriceRepositoryImpl）
///
/// Firestore を利用してセール・価格情報の登録・更新・監視・削除を行うリポジトリ実装。
class PriceRepositoryImpl implements PriceRepository {
  /// @brief デフォルトコンストラクタ
  PriceRepositoryImpl();

  /// @brief 価格情報を追加してドキュメントIDを返す（セール情報追加画面で保存ボタン押下時）
  /// @param info 登録する価格情報エンティティ
  /// @return 作成されたFirestoreドキュメントのID
  @override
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

  /// @brief 既存の価格情報を更新する（セール情報編集画面で保存ボタン押下時）
  /// @param info 更新後の価格情報エンティティ
  @override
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

  /// @brief カテゴリ別の価格情報を監視する（セール情報一覧画面でカテゴリ表示時）
  /// @param category 監視対象のカテゴリ名
  /// @return 価格情報エンティティのリストを流すストリーム
  @override
  Stream<List<PriceInfo>> watchByCategory(String category) {
    return userCollection('priceInfos')
        .where('category', isEqualTo: category)
        .orderBy('checkedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(_fromDoc).toList());
  }

  /// @brief カテゴリと品種で絞り込んだ価格情報を監視する（価格比較・買い時判定時）
  /// @param category 対象のカテゴリ名
  /// @param itemType 対象の品種名
  /// @return 該当する価格情報エンティティのリストを流すストリーム
  @override
  Stream<List<PriceInfo>> watchByType(String category, String itemType) {
    return userCollection('priceInfos')
        .where('category', isEqualTo: category)
        .where('itemType', isEqualTo: itemType)
        .orderBy('checkedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(_fromDoc).toList());
  }

  /// @brief Firestoreのドキュメントから価格情報エンティティを生成する内部処理
  /// @param doc Firestoreのクエリドキュメントスナップショット
  /// @return 変換後の価格情報エンティティ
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

  /// @brief 指定IDの価格情報を削除する（セール情報詳細・一覧で削除操作時）
  /// @param id 削除対象の価格情報ドキュメントID
  @override
  Future<void> deletePriceInfo(String id) async {
    try {
      await userCollection('priceInfos').doc(id).delete();
    } catch (e, s) {
      log('deletePriceInfo failed', error: e, stackTrace: s);
      rethrow;
    }
  }

  /// @brief 在庫IDに紐づくセール情報を一括削除する（在庫詳細画面で在庫削除時）
  /// @param inventoryId 紐付け元の在庫ID
  @override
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
