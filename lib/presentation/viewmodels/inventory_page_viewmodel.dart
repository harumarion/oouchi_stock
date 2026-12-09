import 'dart:async';
import 'package:flutter/material.dart';

import 'package:oouchi_stock/core/di/dependency_factory.dart';
import 'package:oouchi_stock/domain/entities/category.dart';
import 'package:oouchi_stock/domain/usecases/watch_categories.dart';

/// 在庫一覧画面全体の状態を管理する ViewModel
/// カテゴリの読み込みと更新処理を担当する
class InventoryPageViewModel extends ChangeNotifier {
  final WatchCategories _watchCategories;

  /// Firestore から取得したカテゴリ一覧
  List<Category> categories = [];

  /// カテゴリが読み込み済みかどうか
  bool categoriesLoaded = false;

  StreamSubscription<List<Category>>? _catSub;

  InventoryPageViewModel({
    WatchCategories? watchCategories,
    DependencyFactory? factory,
  }) : _watchCategories = watchCategories ??
            (factory ?? DependencyFactory.instance).createWatchCategories();

  /// 初期カテゴリを読み込み、監視を開始する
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

  /// 設定画面から戻った際などにカテゴリリストを更新する
  void updateCategories(List<Category> list) {
    categories = List<Category>.from(list);
    categoriesLoaded = true;
    notifyListeners();
  }

  /// カテゴリ情報を再読み込みする
  Future<void> refresh() async {
    await _catSub?.cancel();
    categoriesLoaded = false;
    await loadCategories(null);
  }

  @override
  void dispose() {
    _catSub?.cancel();
    super.dispose();
  }
}
