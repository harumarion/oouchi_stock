import 'dart:async';
// Flutter の基本ウィジェットとステート管理を使用
import 'package:flutter/material.dart';
import 'package:oouchi_stock/core/di/dependency_factory.dart';
import 'package:oouchi_stock/core/constants/default_item_types.dart';
import 'package:oouchi_stock/domain/entities/category.dart';
import 'package:oouchi_stock/domain/entities/inventory.dart';
import 'package:oouchi_stock/domain/entities/item_type.dart';
import 'package:oouchi_stock/domain/usecases/update_inventory.dart';
import 'package:oouchi_stock/domain/usecases/watch_categories.dart';
import 'package:oouchi_stock/domain/usecases/watch_item_types.dart';
// アプリ共通の定数を利用
import 'package:oouchi_stock/core/utils/constants.dart';
import 'package:oouchi_stock/presentation/viewmodels/inventory_form_viewmodel.dart';

/// 在庫編集画面の状態を管理する ViewModel
// 商品編集フォームの状態を管理する ViewModel
class EditInventoryViewModel extends ChangeNotifier
    implements InventoryFormViewModel {
  /// 在庫更新ユースケース（在庫編集画面で保存ボタンを押した際に実行）
  final UpdateInventory _usecase =
      DependencyFactory.instance.createUpdateInventory();
  final WatchCategories _watchCategories =
      DependencyFactory.instance.createWatchCategories();
  final WatchItemTypes _watchItemTypes =
      DependencyFactory.instance.createWatchItemTypes();

  /// フォームキー
  @override
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  /// 在庫ID
  String id = '';
  /// 商品名
  @override
  String itemName = '';
  /// 選択中カテゴリ
  @override
  Category? category;
  /// 品種
  @override
  String itemType = '';
  /// 数量
  double quantity = 0;

  /// 1個あたり容量
  @override
  double volume = 0;

  /// 単位
  // 初期の単位を定数から取得
  @override
  String unit = defaultUnits.first;

  /// メモ
  @override
  String note = '';

  /// カテゴリ一覧
  @override
  List<Category> categories = [];
  /// 読み込み済みか
  bool categoriesLoaded = false;
  StreamSubscription<List<Category>>? _catSub;

  /// 品種マップ
  @override
  Map<String, List<String>> typesMap = {};
  StreamSubscription<List<ItemType>>? _typeSub;

  /// Firestore から品種リストを受信済みかどうか
  bool typesLoaded = false;

  /// 単位の選択肢
  // ミリリットル、グラム、キログラムも含めた選択肢
  // 選択可能な単位一覧を定数から生成
  @override
  final List<String> units = List.from(defaultUnits);

  EditInventoryViewModel();

  /// 初期データを読み込む
  void load({
    required String id,
    required String itemName,
    required Category category,
    required String itemType,
    required double quantity,
    required double volume,
    required String unit,
    required String note,
    List<Category>? initialCategories,
  }) {
    this.id = id;
    this.itemName = itemName;
    this.category = category;
    this.itemType = itemType;
    this.quantity = quantity;
    this.volume = volume;
    this.unit = unit;
    this.note = note;
    if (initialCategories != null && initialCategories.isNotEmpty) {
      categories = List.from(initialCategories);
      categoriesLoaded = true;
      notifyListeners();
    } else {
      _catSub?.cancel();
      _catSub = _watchCategories().listen(
        (list) {
          categories = list;
          if (categories.isNotEmpty) {
            final matched = categories.firstWhere(
              (c) => c.id == this.category?.id,
              orElse: () => categories.first,
            );
            this.category = matched;
          }
          categoriesLoaded = true;
          notifyListeners();
        },
        onError: (e, s) {
          debugPrint('EditInventoryViewModel watchCategories failed: $e\n$s');
          categoriesLoaded = true;
          notifyListeners();
        },
      );
    }
    _typeSub?.cancel();
    _typeSub = _watchItemTypes().listen(
      (items) async {
        if (items.isEmpty) {
          await insertDefaultItemTypes();
          return;
        }
        typesMap = {};
        for (final item in items) {
          final list = typesMap.putIfAbsent(item.category, () => []);
          if (!list.contains(item.name)) {
            list.add(item.name);
          }
        }
        // リストを取得できたのでフラグを立てる
        typesLoaded = true;
        final types = typesMap[this.category?.name];
        if (types != null && types.isNotEmpty) {
          if (this.itemType.isEmpty || !types.contains(this.itemType)) {
            this.itemType = types.first;
          }
        } else if (this.itemType.isEmpty) {
          this.itemType = itemTypeOther;
        }
        notifyListeners();
      },
      onError: (e, s) {
        debugPrint('EditInventoryViewModel watchItemTypes failed: $e\n$s');
      },
    );
  }

  /// カテゴリ変更処理
  void changeCategory(Category value) {
    category = value;
    final types = typesMap[value.name];
    if (types != null && types.isNotEmpty) {
      itemType = types.first;
    } else {
      itemType = itemTypeOther;
    }
    notifyListeners();
  }

  /// 品種変更処理
  void changeItemType(String value) {
    itemType = value;
    notifyListeners();
  }

  /// 容量設定処理
  void setVolume(String value) {
    final v = double.tryParse(value) ?? 0;
    volume = v;
    notifyListeners();
  }

  /// 単位設定処理
  void setUnit(String value) {
    unit = value;
    notifyListeners();
  }

  /// メモ設定処理
  void setNote(String value) {
    note = value;
  }

  /// 商品名設定処理
  void setItemName(String value) {
    itemName = value;
  }

  /// 更新処理
  Future<void> save() async {
    final item = Inventory(
      id: id,
      itemName: itemName,
      category: category?.name ?? '',
      itemType: itemType,
      quantity: quantity,
      volume: volume,
      totalVolume: quantity * volume,
      unit: unit,
      note: note,
      createdAt: DateTime.now(),
    );
    await _usecase(item);
  }

  /// 監視解除
  void disposeSubscriptions() {
    _catSub?.cancel();
    _typeSub?.cancel();
  }
}
