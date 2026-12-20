import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:oouchi_stock/domain/entities/buy_item.dart';
import 'package:oouchi_stock/domain/repositories/buy_list_repository.dart';

/// @brief 買い物リストリポジトリ実装（BuyListRepositoryImpl）
///
/// SharedPreferences を用いて買い物リストと手動削除済み在庫IDを永続化・監視するリポジトリ実装。
/// アプリ全体で同一インスタンスを共有するシングルトンとして実装する。
class BuyListRepositoryImpl implements BuyListRepository {
  /// @brief シングルトン用のプライベートコンストラクタ
  BuyListRepositoryImpl._internal();

  /// _instance: アプリ全体で共有するシングルトンインスタンス
  static final BuyListRepositoryImpl _instance = BuyListRepositoryImpl._internal();

  /// @brief シングルトンインスタンスを取得するファクトリコンストラクタ
  /// @return BuyListRepositoryImpl の共有インスタンス
  factory BuyListRepositoryImpl() => _instance;

  /// @brief テスト用に内部状態を初期化する
  static void resetForTest() {
    _instance._initialized = false;
    _instance._items = [];
    _instance._ignoredIds = [];
  }

  /// _key: SharedPreferences に買い物リストを保存する際のキー
  static const _key = 'buy_list_items';

  /// _ignoreKey: 手動削除した在庫ID一覧を保存するキー
  static const _ignoreKey = 'buy_list_ignore';

  /// _controller: リスト更新通知用のブロードキャストストリームコントローラ
  final StreamController<List<BuyItem>> _controller =
      StreamController<List<BuyItem>>.broadcast();

  /// _initialized: ストレージからの初回読み込みが完了しているかどうか
  bool _initialized = false;

  /// _items: メモリ上にキャッシュされた現在の買い物リスト
  List<BuyItem> _items = [];

  /// _ignoredIds: 自動追加を抑止する手動削除済み在庫ID一覧
  List<String> _ignoredIds = [];

  /// @brief SharedPreferences のインスタンスを取得する
  /// @return SharedPreferences インスタンス
  Future<SharedPreferences> get _prefs async =>
      await SharedPreferences.getInstance();

  /// @brief 初回のみストレージから買い物リストと無視ID一覧を読み込む内部処理
  Future<void> _init() async {
    if (_initialized) return;
    final prefs = await _prefs;
    final items = prefs.getStringList(_key) ?? [];
    final ignored = prefs.getStringList(_ignoreKey) ?? [];
    _items = items.map(BuyItem.fromKey).toList();
    _ignoredIds = List<String>.from(ignored);
    _initialized = true;
  }

  /// @brief 買い物リストの変更を監視する（買い物リスト画面表示時）
  /// @return 買い物アイテムのリストを流すストリーム
  @override
  Stream<List<BuyItem>> watchItems() async* {
    await _init();
    yield List<BuyItem>.from(_items);
    yield* _controller.stream;
  }

  /// @brief 買い物リストにアイテムを追加して保存する（追加操作・自動追加時）
  /// @param item 追加する買い物アイテム
  @override
  Future<void> addItem(BuyItem item) async {
    await _init();
    // メモリキャッシュに既に存在する場合は SharedPreferences への重複書き込みを回避
    if (_items.any((e) => e.key == item.key)) {
      return;
    }
    _items.add(item);
    final prefs = await _prefs;
    await prefs.setStringList(_key, _items.map((e) => e.key).toList());
    _controller.add(List<BuyItem>.from(_items));
  }

  /// @brief 買い物リストからアイテムを削除して保存する（買い物リスト画面で削除・購入完了時）
  /// @param item 削除対象の買い物アイテム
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

  /// @brief 手動削除した在庫IDを記録する（自動再追加を防止するため）
  /// @param id 無視リストに追加する在庫ID
  @override
  Future<void> addIgnoredId(String id) async {
    await _init();
    if (_ignoredIds.contains(id)) return;
    _ignoredIds.add(id);
    final prefs = await _prefs;
    await prefs.setStringList(_ignoreKey, _ignoredIds);
  }

  /// @brief 手動削除の記録を解除する（在庫補充や在庫削除時）
  /// @param id 無視リストから解除する在庫ID
  @override
  Future<void> removeIgnoredId(String id) async {
    await _init();
    if (_ignoredIds.remove(id)) {
      final prefs = await _prefs;
      await prefs.setStringList(_ignoreKey, _ignoredIds);
    }
  }

  /// @brief 記録されている手動削除済み在庫ID一覧を取得する
  /// @return 手動削除済み在庫IDのリスト
  @override
  Future<List<String>> loadIgnoredIds() async {
    await _init();
    return List<String>.from(_ignoredIds);
  }

  /// @brief 指定した在庫IDに紐づく買い物アイテムを削除する（在庫削除時）
  /// @param inventoryId 削除対象の在庫ID
  @override
  Future<void> removeItemsByInventoryId(String inventoryId) async {
    await _init();
    final prefs = await _prefs;
    final list = prefs.getStringList(_key) ?? [];
    list.removeWhere((key) {
      final parts = key.split('|');
      return parts.length >= 3 && parts[2] == inventoryId;
    });
    await prefs.setStringList(_key, list);
    _items = list.map(BuyItem.fromKey).toList();
    await removeIgnoredId(inventoryId);
    _controller.add(List<BuyItem>.from(_items));
  }
}
