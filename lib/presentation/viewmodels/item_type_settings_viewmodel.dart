import 'dart:async';
import 'package:flutter/material.dart';

import 'package:oouchi_stock/core/di/dependency_factory.dart';
import 'package:oouchi_stock/core/constants/default_item_types.dart';
import 'package:oouchi_stock/domain/entities/item_type.dart';
import 'package:oouchi_stock/domain/repositories/item_type_repository.dart';
import 'package:oouchi_stock/domain/usecases/watch_item_types.dart';

/// 品種設定画面の状態を管理する ViewModel
class ItemTypeSettingsViewModel extends ChangeNotifier {
  final ItemTypeRepository _repository;
  final WatchItemTypes _watchItemTypes;
  late final StreamSubscription<List<ItemType>> _sub;

  /// 品種一覧
  List<ItemType> list = [];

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
          await insertDefaultItemTypes();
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

  /// 品種を削除する
  Future<void> delete(ItemType item) async {
    try {
      await _repository.deleteItemType(item.id);
    } catch (e, s) {
      debugPrint('品種削除失敗: $e\n$s');
      rethrow;
    }
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
