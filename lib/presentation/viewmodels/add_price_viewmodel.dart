// Flutter の基本ウィジェットとステート管理を使用
import 'package:flutter/material.dart';

import 'package:oouchi_stock/domain/entities/inventory.dart';
import 'package:oouchi_stock/domain/entities/price_info.dart';
import 'package:oouchi_stock/domain/usecases/add_price_info.dart';
import 'package:oouchi_stock/domain/usecases/fetch_all_inventory.dart';
import 'package:oouchi_stock/core/di/dependency_factory.dart';

/// @brief セール情報追加画面（AddPricePage）の状態を管理する ViewModel
///
/// セール情報の入力値管理、対象在庫の選択状態、および保存後の買い物予報・リスト自動評価を担当する。
class AddPriceViewModel extends ChangeNotifier {
  /// _factory: DI ファクトリ（セール登録画面で利用する依存を管理）
  final DependencyFactory _factory;

  /// _usecase: セール情報追加ユースケース
  final AddPriceInfo _usecase;

  /// _fetchInventory: 在庫一覧取得ユースケース
  final FetchAllInventory _fetchInventory;

  /// formKey: セール情報登録フォームのバリデーション用キー
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  /// inventory: 選択中の対象在庫
  Inventory? inventory;

  /// inventories: 選択候補の在庫一覧
  List<Inventory> inventories = [];

  /// loaded: 初期データの読み込みが完了したかどうか
  bool loaded = false;

  /// count: 入力中の購入数量
  double count = 0;

  /// volume: 入力中の1個あたり容量
  double volume = 0;

  /// regularPrice: 入力中の通常価格
  double regularPrice = 0;

  /// salePrice: 入力中のセール価格
  double salePrice = 0;

  /// shop: 入力中の購入店舗名
  String shop = '';

  /// approvalUrl: 入力中の承認ページ URL
  String approvalUrl = '';

  /// memo: 入力中のメモ
  String memo = '';

  /// expiry: 選択中のセール終了日
  DateTime expiry = DateTime.now();

  /// @brief セール情報追加画面用の ViewModel を生成し、初期データ読み込みを開始する
  /// @param factory テスト時などに差し替え可能な DI ファクトリ
  AddPriceViewModel({DependencyFactory? factory})
      : _factory = factory ?? DependencyFactory.instance,
        _usecase =
            (factory ?? DependencyFactory.instance).createAddPriceInfo(),
        _fetchInventory =
            (factory ?? DependencyFactory.instance).createFetchAllInventory() {
    _init();
  }

  /// @brief 数量と1個あたり容量から合計容量を計算して返す
  /// @return 合計容量（count * volume）
  double get totalVolume => count * volume;

  /// @brief 合計容量とセール価格から単価を計算して返す
  /// @return 単価（合計容量が0の場合は 0）
  double get unitPrice => totalVolume == 0 ? 0 : salePrice / totalVolume;

  /// @brief 画面初期化時に在庫一覧を取得し、先頭の在庫を初期選択する
  /// @return 非同期処理の完了を表す Future
  Future<void> _init() async {
    expiry = DateTime.now();
    inventories = await _fetchInventory();
    if (inventories.isNotEmpty) inventory = inventories.first;
    loaded = true;
    notifyListeners();
  }

  /// @brief セール情報追加画面で保存ボタンを押した際にセール情報を登録し、買い物予報・買い物リストへの自動追加を評価する
  /// @return 非同期処理の完了を表す Future
  Future<void> save() async {
    if (inventory == null) return;
    final info = PriceInfo(
      id: '',
      inventoryId: inventory!.id,
      checkedAt: DateTime.now(),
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
    // セール情報登録後、買い物予報・買い物リストへの自動追加を評価
    final settings = await _factory.loadPurchaseDecisionSettings();
    final decision = _factory.createPurchaseDecision(
      threshold: 2,
      settings: settings,
    );
    final prediction =
        _factory.createAutoAddPredictionItem(decision);
    await prediction(inventory!, info);
    // セール登録後、買い物リストへの自動追加も評価
    final buy = _factory.createAutoAddBuyItem(decision);
    await buy(inventory!, info);
  }
}
