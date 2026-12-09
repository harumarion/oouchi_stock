import 'dart:async';
// Flutter の基本ウィジェットとステート管理を使用
import 'package:flutter/material.dart';
import 'package:oouchi_stock/core/di/dependency_factory.dart';
import 'package:oouchi_stock/core/constants/default_item_types.dart';
import 'package:oouchi_stock/domain/entities/category.dart';
import 'package:oouchi_stock/domain/entities/inventory.dart';
import 'package:oouchi_stock/domain/entities/item_type.dart';
import 'package:oouchi_stock/domain/usecases/add_inventory.dart';
import 'package:oouchi_stock/domain/usecases/watch_categories.dart';
import 'package:oouchi_stock/domain/usecases/watch_item_types.dart';
// アプリ共通の定数を利用
import 'package:oouchi_stock/core/utils/constants.dart';
import 'package:oouchi_stock/presentation/viewmodels/inventory_form_viewmodel.dart';

/// 商品追加画面の状態を管理する ViewModel
// 商品追加フォームの状態を管理する ViewModel
class AddInventoryViewModel extends ChangeNotifier
    implements InventoryFormViewModel {
  /// 在庫追加ユースケース（在庫追加画面の保存処理で利用）
  final AddInventory _usecase =
      DependencyFactory.instance.createAddInventory();
  final WatchCategories _watchCategories =
      DependencyFactory.instance.createWatchCategories();
  final WatchItemTypes _watchItemTypes =
      DependencyFactory.instance.createWatchItemTypes();

  /// フォームキー
  @override
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  /// 商品名
  @override
  String itemName = '';

  /// 選択中のカテゴリ
  @override
  Category? category;

  /// 品種
  /// 初期値を空文字にするとドロップダウンの値がリストに存在せず
  /// 例外が発生する可能性があるため `itemTypeOther` で初期化
  @override
  String itemType = itemTypeOther;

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

  /// カテゴリが読み込まれたか
  bool categoriesLoaded = false;

  StreamSubscription<List<Category>>? _catSub;
  @override
  Map<String, List<String>> typesMap = {};
  StreamSubscription<List<ItemType>>? _typeSub;

  /// 単位の選択肢
  // 入力フォームで選べる単位一覧。ミリリットル、グラム、キログラムも追加
  // 選択可能な単位一覧を定数から生成
  @override
  final List<String> units = List.from(defaultUnits);

  AddInventoryViewModel();

  /// 総容量を計算
  double get totalVolume => quantity * volume;

  /// 初期データ読み込み
  void load(List<Category>? initialCategories) {
    if (initialCategories != null && initialCategories.isNotEmpty) {
      categories = List.from(initialCategories);
      category = categories.first;
      categoriesLoaded = true;
      notifyListeners();
    } else {
      _catSub?.cancel();
      _catSub = _watchCategories().listen(
        (list) {
          categories = list;
          if (categories.isNotEmpty &&
              categories.every(
                  (c) => c.id != category?.id && c.name != category?.name)) {
            category = categories.first;
          }
          categoriesLoaded = true;
          notifyListeners();
        },
        onError: (e, s) {
          debugPrint('AddInventoryViewModel watchCategories failed: $e\n$s');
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
        if (category != null) {
          final types = typesMap[category!.name];
          if (types != null && types.isNotEmpty) {
            itemType = types.first;
          } else {
            itemType = itemTypeOther;
          }
        }
        notifyListeners();
      },
      onError: (e, s) {
        debugPrint('AddInventoryViewModel watchItemTypes failed: $e\n$s');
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

  /// 個数増減処理
  void changeQuantity(double delta) {
    quantity += delta;
    // 個数は0以上とし、マイナスにはならないようにする
    if (quantity < 0) quantity = 0;
    quantity = double.parse(quantity.toStringAsFixed(0));
    notifyListeners();
  }

  /// 容量設定処理
  void setVolume(String v) {
    volume = double.tryParse(v) ?? 1.0;
    notifyListeners();
  }

  /// 単位設定処理
  void setUnit(String v) {
    unit = v;
    notifyListeners();
  }

  /// 入力フォームの内容を初期化
  void resetFields() {
    itemName = '';
    note = '';
    quantity = 0;
    volume = 0;
    notifyListeners();
  }

  /// メモ設定処理
  void setNote(String v) {
    note = v;
  }

  /// 商品名設定処理
  void setItemName(String v) {
    itemName = v;
  }

  /// 在庫保存
  Future<void> save() async {
    final item = Inventory(
      id: '',
      itemName: itemName,
      category: category?.name ?? '',
      itemType: itemType,
      quantity: quantity,
      volume: volume,
      totalVolume: quantity * volume,
      unit: unit,
      note: note,
      monthlyConsumption: 0,
      createdAt: DateTime.now(),
    );
    await _usecase(item);
  }

  /// 監視を解除
  void disposeSubscriptions() {
    _catSub?.cancel();
    _typeSub?.cancel();
  }
}
