import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:oouchi_stock/domain/entities/buy_item.dart';
import 'package:oouchi_stock/domain/repositories/buy_prediction_repository.dart';

/// @brief 買い物予報リポジトリ実装（BuyPredictionRepositoryImpl）
///
/// SharedPreferences を用いて買い物予報リストを保存・監視するリポジトリ実装。
class BuyPredictionRepositoryImpl implements BuyPredictionRepository {
  /// _key: SharedPreferences に買い物予報リストを保存するキー
  static const _key = 'buy_prediction_items';

  /// _controller: 買い物予報リストの変更を通知するブロードキャストストリームコントローラ
  final StreamController<List<BuyItem>> _controller =
      StreamController<List<BuyItem>>.broadcast();

  /// _initialized: ストレージからの初回読み込みが完了しているかどうか
  bool _initialized = false;

  /// _items: メモリ上に保持している買い物予報アイテム一覧
  List<BuyItem> _items = [];

  /// @brief SharedPreferences のインスタンスを取得する
  /// @return SharedPreferences インスタンス
  Future<SharedPreferences> get _prefs async =>
      await SharedPreferences.getInstance();

  /// @brief 初回のみストレージから買い物予報データを読み込む内部処理
  Future<void> _init() async {
    if (_initialized) return;
    final prefs = await _prefs;
    final items = prefs.getStringList(_key) ?? [];
    _items = items.map(BuyItem.fromKey).toList();
    _initialized = true;
  }

  /// @brief 買い物予報リストの変更を監視する（買い物予報画面・タブ表示時）
  /// @return 買い物予報アイテムのリストを流すストリーム
  @override
  Stream<List<BuyItem>> watchItems() async* {
    await _init();
    yield List<BuyItem>.from(_items);
    yield* _controller.stream;
  }

  /// @brief 買い物予報リストにアイテムを追加して保存する（予報判定による追加時）
  /// @param item 追加する買い物予報アイテム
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

  /// @brief 買い物予報リストからアイテムを削除して保存する（予報解除・購入時）
  /// @param item 削除対象の買い物予報アイテム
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

  /// @brief 指定した在庫IDに紐づく買い物予報アイテムを削除する（在庫削除時）
  /// @param inventoryId 削除対象の在庫ID
  @override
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
