import 'dart:async';
import 'package:flutter/material.dart';

import 'package:oouchi_stock/core/di/dependency_factory.dart';
import 'package:oouchi_stock/domain/entities/category.dart';
import 'package:oouchi_stock/domain/usecases/watch_categories.dart';

/// セール情報管理画面全体の状態を管理する ViewModel
class PriceListViewModel extends ChangeNotifier {
  final WatchCategories _watchCategories;

  /// カテゴリ一覧
  List<Category> categories = [];

  /// 読み込み完了フラグ
  bool loaded = false;

  StreamSubscription<List<Category>>? _sub;

  PriceListViewModel({
    WatchCategories? watchCategories,
    DependencyFactory? factory,
  }) : _watchCategories = watchCategories ??
            (factory ?? DependencyFactory.instance).createWatchCategories();

  /// カテゴリを読み込み監視する
  Future<void> load() async {
    await _sub?.cancel();
    _sub = _watchCategories().listen(
      (list) {
        categories = list;
        loaded = true;
        notifyListeners();
      },
      onError: (e, s) {
        debugPrint('PriceListViewModel.load failed: $e\n$s');
        loaded = true;
        notifyListeners();
      },
    );
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
