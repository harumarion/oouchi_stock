import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:oouchi_stock/domain/entities/history_entry.dart';
import 'package:oouchi_stock/domain/entities/inventory.dart';
import 'package:oouchi_stock/domain/repositories/inventory_repository.dart';
import 'package:oouchi_stock/data/datasources/inventory_remote_data_source.dart';
import 'package:oouchi_stock/data/mappers/inventory_mapper.dart';

/// @brief 在庫リポジトリ実装（InventoryRepositoryImpl）
///
/// Firestore実装の在庫リポジトリ。
/// 在庫関連画面全体で利用されるデータ取得・監視・登録・更新・削除処理の窓口を担う。
class InventoryRepositoryImpl implements InventoryRepository {
  /// _remoteDataSource: Firestoreへの在庫操作を行うリモートデータソース
  final InventoryRemoteDataSource _remoteDataSource;

  /// _mapper: Firestoreドキュメントとエンティティの相互変換を行うマッパー
  final InventoryMapper _mapper;

  /// @brief 依存関係を注入可能なコンストラクタ
  /// @param remoteDataSource テスト等で差し替え可能なリモートデータソース
  /// @param mapper テスト等で差し替え可能なマッパー
  InventoryRepositoryImpl({
    InventoryRemoteDataSource? remoteDataSource,
    InventoryMapper? mapper,
  })  : _remoteDataSource = remoteDataSource ?? const InventoryRemoteDataSource(),
        _mapper = mapper ?? const InventoryMapper();

  /// @brief カテゴリごとの在庫を監視する（在庫一覧画面でカテゴリタブ表示時）
  /// @param category 監視対象のカテゴリ名
  /// @return 在庫エンティティのリストを流すストリーム
  @override
  Stream<List<Inventory>> watchByCategory(String category) {
    return _remoteDataSource
        .watchInventoriesByCategory(category)
        .map((docs) => docs.map(_mapper.fromQueryDocument).toList());
  }

  /// @brief 全在庫を取得する（買い物予報・統計計算時など）
  /// @return 全在庫エンティティのリスト
  @override
  Future<List<Inventory>> fetchAll() async {
    final docs = await _remoteDataSource.fetchAllInventories();
    if (docs.isEmpty) {
      return [];
    }
    return docs.map(_mapper.fromQueryDocument).toList();
  }

  /// @brief 在庫を追加してIDを返す（在庫追加画面で保存ボタン押下時）
  /// @param inventory 追加する在庫エンティティ
  /// @return 作成された在庫ドキュメントのID
  @override
  Future<String> addInventory(Inventory inventory) {
    final data = {
      'itemName': inventory.itemName,
      'category': inventory.category,
      'itemType': inventory.itemType,
      'quantity': inventory.quantity,
      'volume': inventory.volume,
      'totalVolume': inventory.totalVolume,
      'unit': inventory.unit,
      'note': inventory.note,
      'monthlyConsumption': inventory.monthlyConsumption,
      'createdAt': Timestamp.fromDate(inventory.createdAt),
    };
    return _remoteDataSource.addInventory(data, inventory.quantity);
  }

  /// @brief 数量を増減させる（在庫一覧画面のカードで+/-ボタン押下時）
  /// @param id 対象の在庫ID
  /// @param amount 増減数量
  /// @param type 履歴種別
  @override
  Future<void> updateQuantity(String id, double amount, String type) {
    return _remoteDataSource.updateQuantity(id, amount, type);
  }

  /// @brief 在庫情報を更新する（在庫編集画面で保存ボタン押下時）
  /// @param inventory 更新後の在庫エンティティ
  @override
  Future<void> updateInventory(Inventory inventory) {
    final updateData = {
      'itemName': inventory.itemName,
      'category': inventory.category,
      'itemType': inventory.itemType,
      'volume': inventory.volume,
      'totalVolume': inventory.totalVolume,
      'unit': inventory.unit,
      'note': inventory.note,
    };
    return _remoteDataSource.updateInventory(inventory.id, updateData);
  }

  /// @brief 指定IDの在庫情報をストリームで取得する（在庫詳細画面で表示内容をリアルタイム更新時）
  /// @param inventoryId 監視対象の在庫ID
  /// @return 在庫エンティティ（存在しない場合はnull）を流すストリーム
  @override
  Stream<Inventory?> watchInventory(String inventoryId) {
    return _remoteDataSource
        .watchInventory(inventoryId)
        .map(_mapper.fromDocument);
  }

  /// @brief 履歴を監視する（在庫詳細画面の履歴タブ表示時）
  /// @param inventoryId 対象の在庫ID
  /// @return 履歴エンティティのリストを流すストリーム
  @override
  Stream<List<HistoryEntry>> watchHistory(String inventoryId) {
    return _remoteDataSource
        .watchHistory(inventoryId)
        .map((docs) => docs.map(_mapper.fromHistoryDocument).toList());
  }

  /// @brief 棚卸しを記録する（在庫詳細画面で棚卸しボタン押下時）
  /// @param id 対象の在庫ID
  /// @param before 棚卸し前の数量
  /// @param after 棚卸し後の数量
  /// @param diff 数量の差分
  @override
  Future<void> stocktake(
      String id, double before, double after, double diff) {
    return _remoteDataSource.stocktake(id, before, after, diff);
  }

  /// @brief 在庫を削除する（在庫詳細画面で削除操作時）
  /// @param id 削除対象の在庫ID
  @override
  Future<void> deleteInventory(String id) {
    return _remoteDataSource.deleteInventory(id);
  }

  /// @brief 残量が一定以下の在庫を監視する（買い物リスト画面で残量不足検知時）
  /// @param threshold 購入判定となる総容量の閾値
  /// @return 閾値以下の在庫エンティティリストを流すストリーム
  @override
  Stream<List<Inventory>> watchNeedsBuy(double threshold) {
    return _remoteDataSource
        .watchNeedsBuy(threshold)
        .map((docs) => docs.map(_mapper.fromQueryDocument).toList());
  }
}
