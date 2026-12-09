import 'package:flutter/material.dart';

import 'package:oouchi_stock/domain/entities/inventory.dart';
import 'package:oouchi_stock/domain/entities/price_info.dart';
import 'package:oouchi_stock/domain/usecases/update_price_info.dart';
import 'package:oouchi_stock/domain/usecases/fetch_all_inventory.dart';
import 'package:oouchi_stock/core/di/dependency_factory.dart';

/// セール情報編集画面の状態を管理する ViewModel
class EditPriceViewModel extends ChangeNotifier {
  /// セール情報更新ユースケース
  final UpdatePriceInfo _usecase;

  /// 在庫一覧取得ユースケース
  final FetchAllInventory _fetchInventory;

  /// フォームキー
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  /// 編集対象のセール情報
  late PriceInfo original;

  /// 選択中の在庫
  Inventory? inventory;
  /// 在庫一覧
  List<Inventory> inventories = [];
  /// データ読み込み済みか
  bool loaded = false;

  /// 数量
  double count = 1;
  /// 容量
  double volume = 1;
  /// 通常価格
  double regularPrice = 0;
  /// セール価格
  double salePrice = 0;
  /// 購入店舗
  String shop = '';
  /// 承認ページURL
  String approvalUrl = '';
  /// メモ
  String memo = '';
  /// セール終了日
  DateTime expiry = DateTime.now();

  EditPriceViewModel(PriceInfo info, {DependencyFactory? factory})
      : _usecase =
            (factory ?? DependencyFactory.instance).createUpdatePriceInfo(),
        _fetchInventory =
            (factory ?? DependencyFactory.instance).createFetchAllInventory() {
    original = info;
    _init();
  }

  /// 合計容量計算
  double get totalVolume => count * volume;
  /// 単価計算
  double get unitPrice => totalVolume == 0 ? 0 : salePrice / totalVolume;

  Future<void> _init() async {
    inventories = await _fetchInventory();
    if (inventories.isNotEmpty) {
      inventory = inventories.firstWhere(
        (e) => e.id == original.inventoryId,
        orElse: () => inventories.first,
      );
    }
    count = original.count;
    volume = original.volume;
    regularPrice = original.regularPrice;
    salePrice = original.salePrice;
    shop = original.shop;
    approvalUrl = original.approvalUrl;
    memo = original.memo;
    expiry = original.expiry;
    loaded = true;
    notifyListeners();
  }

  /// セール情報を更新し、更新後の情報を返す
  Future<PriceInfo?> save() async {
    if (inventory == null) return null;
    final info = PriceInfo(
      id: original.id,
      inventoryId: inventory!.id,
      checkedAt: original.checkedAt,
      category: inventory!.category,
      itemType: inventory!.itemType,
      itemName: inventory!.itemName,
      count: count,
      unit: inventory!.unit,
      volume: volume,
      totalVolume: totalVolume,
      regularPrice: regularPrice,
      salePrice: salePrice,
      shop: shop,
      approvalUrl: approvalUrl,
      memo: memo,
      unitPrice: unitPrice,
      expiry: expiry,
    );
    await _usecase(info);
    // 保存成功時は保持している元データを更新
    original = info;
    return info;
  }
}
