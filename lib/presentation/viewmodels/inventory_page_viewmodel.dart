import 'dart:async';
import 'package:flutter/material.dart';

import 'package:oouchi_stock/core/di/dependency_factory.dart';
import 'package:oouchi_stock/domain/entities/category.dart';
import 'package:oouchi_stock/domain/usecases/watch_categories.dart';

/// @brief 在庫一覧画面全体（InventoryPage）の状態を管理する ViewModel
///
/// カテゴリタブの読み込み、並び順適用、および設定変更後の更新処理を担当する。
class InventoryPageViewModel extends ChangeNotifier {
  /// _watchCategories: カテゴリ監視ユースケース
  final WatchCategories _watchCategories;

  /// categories: Firestore から取得し表示順を適用したカテゴリ一覧
  List<Category> categories = [];

  /// categoriesLoaded: カテゴリ一覧の読み込みが完了したかどうか
  bool categoriesLoaded = false;

  /// _catSub: カテゴリ監視ストリームの購読オブジェクト
  StreamSubscription<List<Category>>? _catSub;

  /// @brief 在庫一覧画面用の ViewModel を生成する
  /// @param watchCategories 差し替え用のカテゴリ監視ユースケース
  /// @param factory テスト時などに差し替え可能な DI ファクトリ
  InventoryPageViewModel({
    WatchCategories? watchCategories,
    DependencyFactory? factory,
  }) : _watchCategories = watchCategories ??
            (factory ?? DependencyFactory.instance).createWatchCategories();

  /// @brief 在庫一覧画面の初期表示時に初期カテゴリを読み込み、監視を開始する
  /// @param initial 呼び出し元から渡される初期カテゴリ一覧
  /// @return 非同期処理の完了を表す Future
  Future<void> loadCategories(List<Category>? initial) async {
    await _catSub?.cancel();
    if (initial != null && initial.isNotEmpty) {
      categories = await _watchCategories.applyOrder(initial);
      categoriesLoaded = true;
      notifyListeners();
    } else {
      _catSub = _watchCategories().listen(
        (list) {
          categories = list;
          categoriesLoaded = true;
          notifyListeners();
        },
        onError: (e, s) {
          debugPrint('InventoryPageViewModel.loadCategories failed: $e\n$s');
          categoriesLoaded = true;
          notifyListeners();
        },
      );
    }
  }

  /// @brief 設定画面から戻った際などにカテゴリリストを更新して画面へ通知する
  /// @param list 更新後のカテゴリ一覧
  void updateCategories(List<Category> list) {
    categories = List<Category>.from(list);
    categoriesLoaded = true;
    notifyListeners();
  }

  /// @brief 在庫一覧画面で再読み込み操作を行った際にカテゴリ情報を再取得する
  /// @return 非同期処理の完了を表す Future
  Future<void> refresh() async {
    await _catSub?.cancel();
    categoriesLoaded = false;
    await loadCategories(null);
  }

  /// @brief ViewModel 破棄時にカテゴリ監視ストリームの購読を解除する
  @override
  void dispose() {
    _catSub?.cancel();
    super.dispose();
  }
}
