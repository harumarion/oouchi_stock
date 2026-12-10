import 'dart:async';
import 'package:flutter/material.dart';

import 'package:oouchi_stock/core/di/dependency_factory.dart';
import 'package:oouchi_stock/domain/entities/category.dart';
import 'package:oouchi_stock/domain/usecases/watch_categories.dart';

/// @brief セール情報管理画面全体（PriceListPage）の状態を管理する ViewModel
///
/// カテゴリ一覧の監視と読み込み状態の管理を担当する。
class PriceListViewModel extends ChangeNotifier {
  /// _watchCategories: カテゴリ監視ユースケース
  final WatchCategories _watchCategories;

  /// categories: Firestore から取得したカテゴリ一覧
  List<Category> categories = [];

  /// loaded: カテゴリ一覧の読み込みが完了したかどうか
  bool loaded = false;

  /// _sub: カテゴリ監視ストリームの購読オブジェクト
  StreamSubscription<List<Category>>? _sub;

  /// @brief セール情報管理画面用の ViewModel を生成する
  /// @param watchCategories 差し替え用のカテゴリ監視ユースケース
  /// @param factory テスト時などに差し替え可能な DI ファクトリ
  PriceListViewModel({
    WatchCategories? watchCategories,
    DependencyFactory? factory,
  }) : _watchCategories = watchCategories ??
            (factory ?? DependencyFactory.instance).createWatchCategories();

  /// @brief セール情報管理画面の初期表示時にカテゴリ一覧の監視を開始する
  /// @return 非同期処理の完了を表す Future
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

  /// @brief ViewModel 破棄時にカテゴリ監視ストリームの購読を解除する
  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
