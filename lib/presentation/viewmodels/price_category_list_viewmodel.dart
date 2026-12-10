import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:oouchi_stock/domain/entities/buy_item.dart';
import 'package:oouchi_stock/domain/entities/price_info.dart';
import 'package:oouchi_stock/domain/usecases/add_buy_item.dart';
import 'package:oouchi_stock/domain/usecases/delete_price_info.dart';
import 'package:oouchi_stock/domain/usecases/watch_price_by_category.dart';
import 'package:oouchi_stock/core/di/dependency_factory.dart';

/// @brief セール情報管理画面（PriceListPage）のカテゴリタブ状態を管理する ViewModel
///
/// カテゴリ別セール情報の監視、検索・並び替え・期限切れフィルタ、削除、買い物リスト追加を担当する。
class PriceCategoryListViewModel extends ChangeNotifier {
  /// _factory: DI ファクトリ（セールカテゴリ画面で利用する依存を集約）
  final DependencyFactory _factory;

  /// category: 表示対象のカテゴリ名
  final String category;

  /// _watch: カテゴリ別セール情報監視ユースケース
  final WatchPriceByCategory _watch;

  /// _delete: セール情報削除ユースケース
  final DeletePriceInfo _delete;

  /// _addBuy: 買い物リスト追加ユースケース
  final AddBuyItem _addBuy;

  /// _debounceDuration: 検索フィルタリングを遅延させるデバウンス待機時間
  final Duration _debounceDuration;

  /// search: 検索バーに入力された検索文字列
  String search = '';

  /// sort: 並び替え条件（'updated' / 'alphabet' / 'unitPrice'）
  String sort = 'updated';

  /// showExpired: セール期限切れの情報を一覧に表示するかどうか
  bool showExpired = false;

  /// controller: 検索バー用の入力コントローラ
  final SearchController controller = SearchController();

  /// _rawItems: Firestore から取得した最新のセール情報一覧
  List<PriceInfo> _rawItems = const [];

  /// _filteredItems: フィルタおよびソート適用後の表示用セール情報一覧
  List<PriceInfo> _filteredItems = const [];

  /// _loading: Firestore から初期データを取得中かどうか
  bool _loading = true;

  /// _errorMessage: 読み込み失敗時のエラーメッセージ
  String? _errorMessage;

  /// _subscription: セール情報一覧ストリームの購読オブジェクト
  StreamSubscription<List<PriceInfo>>? _subscription;

  /// _debounceTimer: 検索入力のデバウンス用タイマー
  Timer? _debounceTimer;

  /// @brief セール情報カテゴリタブ用の ViewModel を生成し、セール情報の監視を開始する
  /// @param category 表示対象のカテゴリ名
  /// @param watch 差し替え用のセール情報監視ユースケース
  /// @param delete 差し替え用のセール情報削除ユースケース
  /// @param addBuy 差し替え用の買い物リスト追加ユースケース
  /// @param debounceDuration 検索デバウンス時間
  /// @param factory テスト時などに差し替え可能な DI ファクトリ
  PriceCategoryListViewModel({
    required this.category,
    WatchPriceByCategory? watch,
    DeletePriceInfo? delete,
    AddBuyItem? addBuy,
    Duration debounceDuration = const Duration(milliseconds: 160),
    DependencyFactory? factory,
  })  : _factory = factory ?? DependencyFactory.instance,
        _watch = watch ??
            (factory ?? DependencyFactory.instance)
                .createWatchPriceByCategory(),
        _delete = delete ??
            (factory ?? DependencyFactory.instance).createDeletePriceInfo(),
        _addBuy = addBuy ??
            (factory ?? DependencyFactory.instance).createAddBuyItem(),
        _debounceDuration = debounceDuration {
    _startWatch();
  }

  /// @brief フィルタ・ソート適用済みの表示用セール情報一覧を取得する
  /// @return 変更不可の表示用セール情報リスト
  UnmodifiableListView<PriceInfo> get filteredItems =>
      UnmodifiableListView(_filteredItems);

  /// @brief セール情報データを読み込み中かどうかを取得する
  /// @return 読み込み中の場合 true
  bool get loading => _loading;

  /// @brief 読み込み失敗時のエラー文言を取得する
  /// @return エラーメッセージ（正常時は null）
  String? get errorMessage => _errorMessage;

  /// @brief カテゴリ別セール情報ストリームの監視を開始し、取得結果をフィルタ処理へ流す
  void _startWatch() {
    _subscription?.cancel();
    _loading = true;
    _errorMessage = null;
    notifyListeners();
    _subscription = _watch(category).listen(
      (items) {
        _rawItems = items;
        _loading = false;
        _errorMessage = null;
        _applyFilters(immediate: true);
      },
      onError: (Object error, StackTrace stack) {
        _loading = false;
        _errorMessage = error.toString();
        notifyListeners();
      },
    );
  }

  /// @brief 検索・期限切れ除外・ソート条件を適用して表示用リストを更新する
  /// @param immediate true の場合はデバウンス待機なしで即時反映する
  void _applyFilters({bool immediate = false}) {
    if (!immediate) {
      _debounceTimer?.cancel();
      _debounceTimer = Timer(_debounceDuration, () => _applyFilters(immediate: true));
      return;
    }

    final now = DateTime.now();
    final query = search.trim().toLowerCase();
    final filtered = _rawItems.where((info) {
      if (!showExpired && info.expiry
          .isBefore(now.subtract(const Duration(days: 1)))) {
        return false;
      }
      if (query.isEmpty) {
        return true;
      }
      return info.itemName.toLowerCase().contains(query) ||
          info.category.toLowerCase().contains(query) ||
          info.itemType.toLowerCase().contains(query);
    }).toList();

    switch (sort) {
      case 'alphabet':
        filtered.sort((a, b) => a.itemType.compareTo(b.itemType));
        break;
      case 'unitPrice':
        filtered.sort((a, b) => a.unitPrice.compareTo(b.unitPrice));
        break;
      default:
        filtered.sort((a, b) => b.checkedAt.compareTo(a.checkedAt));
        break;
    }

    if (!listEquals(filtered, _filteredItems)) {
      _filteredItems = filtered;
    }
    notifyListeners();
  }

  /// @brief セール情報管理画面の検索バー入力時に検索文字列を更新してフィルタを実行する
  /// @param v 入力された検索文字列
  void setSearch(String v) {
    search = v;
    _applyFilters();
  }

  /// @brief セール情報管理画面で並び替え条件を変更した際にソート順を更新して即時反映する
  /// @param v 選択された並び替えキー
  void setSort(String v) {
    sort = v;
    _applyFilters(immediate: true);
  }

  /// @brief セール情報管理画面で期限切れ表示スイッチを切り替えた際に表示設定を更新して即時反映する
  /// @param v 期限切れを表示する場合 true
  void setShowExpired(bool v) {
    showExpired = v;
    _applyFilters(immediate: true);
  }

  /// @brief セール情報管理画面で削除操作を行った際に指定されたセール情報を削除する
  /// @param id 削除対象のセール情報 ID
  /// @return 非同期処理の完了を表す Future
  Future<void> delete(String id) async {
    await _delete(id);
  }

  /// @brief セールカードの追加ボタンを押した際に買い物リストへ商品を追加する
  /// @param info 追加対象のセール情報エンティティ
  /// @return 非同期処理の完了を表す Future
  Future<void> addToBuyList(PriceInfo info) async {
    final item = _factory.createBuyItem(
      info.itemName,
      info.itemType,
      null,
      BuyItemReason.sale,
    );
    await _addBuy(item);
  }

  /// @brief ViewModel 破棄時にタイマー、監視ストリーム、検索コントローラを解放する
  @override
  void dispose() {
    _debounceTimer?.cancel();
    _subscription?.cancel();
    controller.dispose();
    super.dispose();
  }
}
