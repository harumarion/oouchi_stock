import 'package:flutter/material.dart';

import 'package:oouchi_stock/domain/entities/inventory.dart';
import 'package:oouchi_stock/domain/entities/price_info.dart';
import 'package:oouchi_stock/domain/usecases/update_price_info.dart';
import 'package:oouchi_stock/domain/usecases/fetch_all_inventory.dart';
import 'package:oouchi_stock/core/di/dependency_factory.dart';

/// @brief セール情報編集画面（EditPricePage）の状態を管理する ViewModel
///
/// 既存セール情報の読み込み、編集フォーム状態の管理、および更新保存処理を担当する。
class EditPriceViewModel extends ChangeNotifier {
  /// _usecase: セール情報更新ユースケース
  final UpdatePriceInfo _usecase;

  /// _fetchInventory: 在庫一覧取得ユースケース
  final FetchAllInventory _fetchInventory;

  /// formKey: セール情報編集フォームのバリデーション用キー
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  /// original: 編集対象の元セール情報エンティティ
  late PriceInfo original;

  /// inventory: 選択中の対象在庫
  Inventory? inventory;

  /// inventories: 選択候補の在庫一覧
  List<Inventory> inventories = [];

  /// loaded: 初期データの読み込みが完了したかどうか
  bool loaded = false;

  /// count: 編集中の購入数量
  double count = 1;

  /// volume: 編集中の1個あたり容量
  double volume = 1;

  /// regularPrice: 編集中の通常価格
  double regularPrice = 0;

  /// salePrice: 編集中のセール価格
  double salePrice = 0;

  /// shop: 編集中の購入店舗名
  String shop = '';

  /// approvalUrl: 編集中の承認ページ URL
  String approvalUrl = '';

  /// memo: 編集中のメモ
  String memo = '';

  /// expiry: 選択中のセール終了日
  DateTime expiry = DateTime.now();

  /// @brief 編集対象セール情報を受け取り ViewModel を生成し、初期データ読み込みを開始する
  /// @param info 編集対象のセール情報エンティティ
  /// @param factory テスト時などに差し替え可能な DI ファクトリ
  EditPriceViewModel(PriceInfo info, {DependencyFactory? factory})
      : _usecase =
            (factory ?? DependencyFactory.instance).createUpdatePriceInfo(),
        _fetchInventory =
            (factory ?? DependencyFactory.instance).createFetchAllInventory() {
    original = info;
    _init();
  }

  /// @brief 数量と1個あたり容量から合計容量を計算して返す
  /// @return 合計容量（count * volume）
  double get totalVolume => count * volume;

  /// @brief 合計容量とセール価格から単価を計算して返す
  /// @return 単価（合計容量が0の場合は 0）
  double get unitPrice => totalVolume == 0 ? 0 : salePrice / totalVolume;

  /// @brief 画面初期化時に在庫一覧を取得し、元のセール情報から各入力値を復元する
  /// @return 非同期処理の完了を表す Future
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

  /// @brief セール情報編集画面で保存ボタンを押した際にセール情報を更新し、更新後の情報を返す
  /// @return 更新されたセール情報（対象在庫が未選択の場合は null）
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
