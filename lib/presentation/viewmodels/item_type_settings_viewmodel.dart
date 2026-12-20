import 'dart:async';
import 'package:flutter/material.dart';

import 'package:oouchi_stock/core/di/dependency_factory.dart';
import 'package:oouchi_stock/domain/entities/item_type.dart';
import 'package:oouchi_stock/domain/repositories/item_type_repository.dart';
import 'package:oouchi_stock/domain/usecases/watch_item_types.dart';

/// @brief 品種設定画面（ItemTypeSettingsPage）の状態を管理する ViewModel
///
/// 品種一覧のリアルタイム監視、初期データ補完、および品種削除処理を担当する。
class ItemTypeSettingsViewModel extends ChangeNotifier {
  /// _repository: 品種データ操作用リポジトリ
  final ItemTypeRepository _repository;

  /// _watchItemTypes: 品種一覧監視ユースケース
  final WatchItemTypes _watchItemTypes;

  /// _sub: 品種一覧ストリームの購読オブジェクト
  late final StreamSubscription<List<ItemType>> _sub;

  /// list: 画面に表示する品種一覧
  List<ItemType> list = [];

  /// @brief 品種設定画面用の ViewModel を生成し、品種一覧の監視を開始する
  /// @param repository 差し替え用の品種リポジトリ
  /// @param watchItemTypes 差し替え用の品種監視ユースケース
  /// @param factory テスト時などに差し替え可能な DI ファクトリ
  ItemTypeSettingsViewModel({
    ItemTypeRepository? repository,
    WatchItemTypes? watchItemTypes,
    DependencyFactory? factory,
  })  : _repository =
            repository ?? (factory ?? DependencyFactory.instance).itemTypeRepository,
        _watchItemTypes = watchItemTypes ??
            (factory ?? DependencyFactory.instance).createWatchItemTypes() {
    _sub = _watchItemTypes().listen(
      (items) async {
        if (items.isEmpty) {
          await _repository.insertDefaultsIfEmpty();
          return;
        }
        list = items;
        notifyListeners();
      },
      onError: (e, s) {
        debugPrint('ItemTypeSettingsViewModel watch failed: $e\n$s');
      },
    );
  }

  /// @brief 品種設定画面で削除ボタンを押した際に指定された品種を削除する
  /// @param item 削除対象の品種エンティティ
  /// @return 非同期処理の完了を表す Future
  Future<void> delete(ItemType item) async {
    try {
      await _repository.deleteItemType(item.id);
    } catch (e, s) {
      debugPrint('品種削除失敗: $e\n$s');
      rethrow;
    }
  }

  /// @brief ViewModel 破棄時に品種監視ストリームの購読を解除する
  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
