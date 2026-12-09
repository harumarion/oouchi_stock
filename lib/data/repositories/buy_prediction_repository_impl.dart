import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:oouchi_stock/domain/entities/buy_item.dart';
import 'package:oouchi_stock/domain/repositories/buy_prediction_repository.dart';

/// SharedPreferences を用いて買い物予報リストを管理する実装
class BuyPredictionRepositoryImpl implements BuyPredictionRepository {
  static const _key = 'buy_prediction_items';
  final StreamController<List<BuyItem>> _controller =
      StreamController<List<BuyItem>>.broadcast();
  bool _initialized = false;
  List<BuyItem> _items = [];

  /// SharedPreferences のインスタンス取得
  Future<SharedPreferences> get _prefs async =>
      await SharedPreferences.getInstance();

  /// 初回のみストレージからデータを読み込む
  Future<void> _init() async {
    if (_initialized) return;
    final prefs = await _prefs;
    final items = prefs.getStringList(_key) ?? [];
    _items = items.map(BuyItem.fromKey).toList();
    _initialized = true;
  }

  @override
  Stream<List<BuyItem>> watchItems() async* {
    await _init();
    yield List<BuyItem>.from(_items);
    yield* _controller.stream;
  }

  @override
  Future<void> addItem(BuyItem item) async {
    await _init();
    if (_items.any((e) => e.key == item.key)) {
      return;
    }
    _items.add(item);
    final prefs = await _prefs;
    await prefs.setStringList(_key, _items.map((e) => e.key).toList());
    _controller.add(List<BuyItem>.from(_items));
  }

  @override
  Future<void> removeItem(BuyItem item) async {
    await _init();
    final beforeLen = _items.length;
    _items.removeWhere((e) => e.key == item.key);
    if (_items.length == beforeLen) return;
    final prefs = await _prefs;
    await prefs.setStringList(_key, _items.map((e) => e.key).toList());
    _controller.add(List<BuyItem>.from(_items));
  }

  @override
  /// 在庫IDに紐づくアイテムを削除
  Future<void> removeItemsByInventoryId(String inventoryId) async {
    await _init();
    final beforeLen = _items.length;
    _items.removeWhere((item) => item.inventoryId == inventoryId);
    if (_items.length == beforeLen) return;
    final prefs = await _prefs;
    await prefs.setStringList(_key, _items.map((e) => e.key).toList());
    _controller.add(List<BuyItem>.from(_items));
  }
}
