import 'package:flutter/material.dart';
import 'package:oouchi_stock/domain/entities/buy_item.dart';
import 'package:oouchi_stock/domain/usecases/add_buy_item.dart';
import 'package:oouchi_stock/domain/entities/sale_item.dart';
import 'package:oouchi_stock/core/di/dependency_factory.dart';

/// @brief 買い得リスト画面（SaleListPage）の状態を管理する ViewModel
///
/// セール商品一覧の並び替え、検索フィルタ、通知設定、および買い物リストへの追加を担当する。
class SaleListViewModel extends ChangeNotifier {
  /// items: 表示するセール情報一覧（現在は未使用のため空リスト）
  final List<SaleItem> items = [];

  /// notify: セール通知のオン／オフ状態
  bool notify = true;

  /// sort: セール一覧の並び替え条件（'end' / 'discount' / 'unit' / 'recommend'）
  String sort = 'end';

  /// search: 検索バーに入力された検索文字列
  String search = '';

  /// controller: 検索バー用のコントローラ
  final SearchController controller = SearchController();

  /// addBuyItem: 買い物リスト追加ユースケース（セール画面の追加ボタンで利用）
  final AddBuyItem addBuyItem =
      DependencyFactory.instance.createAddBuyItem();

  /// @brief セール一覧画面で「買い物リストに追加」ボタンを押した際に買い物リストへ商品を追加する
  /// @param item 追加する買い物リストアイテム
  /// @return 非同期処理の完了を表す Future
  Future<void> addToBuyList(BuyItem item) async {
    await addBuyItem(item);
  }

  /// @brief 選択中の並び替え条件に従ってセール商品一覧をソートして返す
  /// @return 並び替え済みのセール商品一覧
  List<SaleItem> get sortedItems {
    final sorted = List<SaleItem>.from(items);
    sorted.sort((a, b) {
      if (sort == 'discount') {
        final ad = (a.regularPrice - a.salePrice) / a.regularPrice;
        final bd = (b.regularPrice - b.salePrice) / b.regularPrice;
        return bd.compareTo(ad);
      } else if (sort == 'unit') {
        return a.salePrice.compareTo(b.salePrice);
      } else if (sort == 'recommend') {
        if (a.recommended == b.recommended) return 0;
        return a.recommended ? -1 : 1;
      }
      return a.end.compareTo(b.end);
    });
    return sorted;
  }

  /// @brief 並び替え済み一覧に対して検索文字列で絞り込んだ結果を返す
  /// @return 検索条件に一致するセール商品一覧
  List<SaleItem> get filteredItems =>
      sortedItems
          .where((e) => e.name.contains(search) || e.itemType.contains(search))
          .toList();

  /// @brief 買い得リスト画面で並び替え条件を変更した際にソートキーを更新して画面へ通知する
  /// @param value 新しく選択された並び替えキー
  void updateSort(String value) {
    sort = value;
    notifyListeners();
  }

  /// @brief 買い得リスト画面で通知スイッチを切り替えた際に通知設定を更新して画面へ通知する
  /// @param value 通知を有効にする場合 true
  void updateNotify(bool value) {
    notify = value;
    notifyListeners();
  }

  /// @brief 買い得リスト画面の検索バー入力時に検索文字列を更新して画面へ通知する
  /// @param value 入力された検索文字列
  void setSearch(String value) {
    search = value;
    notifyListeners();
  }

  /// @brief ViewModel 破棄時に検索コントローラを解放する
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}
