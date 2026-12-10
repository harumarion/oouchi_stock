import 'dart:async';
// Flutter の基本ウィジェットとステート管理を使用
import 'package:flutter/material.dart';
import 'package:oouchi_stock/core/di/dependency_factory.dart';
import 'package:oouchi_stock/domain/entities/category.dart';
import 'package:oouchi_stock/domain/entities/inventory.dart';
import 'package:oouchi_stock/domain/entities/item_type.dart';
import 'package:oouchi_stock/domain/usecases/add_inventory.dart';
import 'package:oouchi_stock/domain/usecases/watch_categories.dart';
import 'package:oouchi_stock/domain/usecases/watch_item_types.dart';
// アプリ共通の定数を利用
import 'package:oouchi_stock/core/utils/constants.dart';
import 'package:oouchi_stock/presentation/viewmodels/inventory_form_viewmodel.dart';

/// @brief 商品追加画面（AddInventoryPage）の状態を管理する ViewModel
///
/// 商品追加フォームの入力値管理、カテゴリ・品種の監視、および在庫新規登録処理を担当する。
class AddInventoryViewModel extends ChangeNotifier
    implements InventoryFormViewModel {
  /// _usecase: 在庫追加ユースケース（在庫追加画面の保存処理で利用）
  final AddInventory _usecase =
      DependencyFactory.instance.createAddInventory();

  /// _watchCategories: カテゴリ一覧を監視するユースケース
  final WatchCategories _watchCategories =
      DependencyFactory.instance.createWatchCategories();

  /// _watchItemTypes: 品種一覧を監視するユースケース
  final WatchItemTypes _watchItemTypes =
      DependencyFactory.instance.createWatchItemTypes();

  /// formKey: 商品追加フォームのバリデーション用キー
  @override
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  /// itemName: 入力中の商品名
  @override
  String itemName = '';

  /// category: 選択中のカテゴリ
  @override
  Category? category;

  /// itemType: 選択中の品種（初期値を空文字にするとドロップダウンの値がリストに存在せず例外が発生する可能性があるため `itemTypeOther` で初期化）
  @override
  String itemType = itemTypeOther;

  /// quantity: 入力中の数量
  double quantity = 0;

  /// volume: 入力中の1個あたり容量
  @override
  double volume = 0;

  /// unit: 選択中の単位（初期の単位を定数から取得）
  @override
  String unit = defaultUnits.first;

  /// note: 入力中のメモ
  @override
  String note = '';

  /// categories: 選択可能なカテゴリ一覧
  @override
  List<Category> categories = [];

  /// categoriesLoaded: カテゴリ一覧の初期読み込みが完了したかどうか
  bool categoriesLoaded = false;

  /// _catSub: カテゴリ一覧ストリームの購読オブジェクト
  StreamSubscription<List<Category>>? _catSub;

  /// typesMap: カテゴリ名をキー、品種名リストを値とするマップ
  @override
  Map<String, List<String>> typesMap = {};

  /// _typeSub: 品種一覧ストリームの購読オブジェクト
  StreamSubscription<List<ItemType>>? _typeSub;

  /// units: 入力フォームで選択可能な単位一覧（定数から生成）
  @override
  final List<String> units = List.from(defaultUnits);

  /// @brief 商品追加画面用の ViewModel を生成する
  AddInventoryViewModel();

  /// @brief 数量と1個あたり容量から総容量を計算して返す
  /// @return 計算された総容量（quantity * volume）
  double get totalVolume => quantity * volume;

  /// @brief 商品追加画面の初期表示時にカテゴリと品種の監視を開始する
  /// @param initialCategories 呼び出し元から引き継ぐ初期カテゴリ一覧（未指定時は監視ストリームから取得）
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
          await DependencyFactory.instance.itemTypeRepository
              .insertDefaultsIfEmpty();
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

  /// @brief 商品追加画面でカテゴリ選択を変更した際に選択中カテゴリと品種を更新する
  /// @param value 新しく選択されたカテゴリ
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

  /// @brief 商品追加画面で品種選択を変更した際に品種を更新する
  /// @param value 新しく選択された品種名
  void changeItemType(String value) {
    itemType = value;
    notifyListeners();
  }

  /// @brief 商品追加画面の +/- ボタン操作時に数量を増減させる
  /// @param delta 増減させる数量（正または負の値）
  void changeQuantity(double delta) {
    quantity += delta;
    // 個数は0以上とし、マイナスにはならないようにする
    if (quantity < 0) quantity = 0;
    quantity = double.parse(quantity.toStringAsFixed(0));
    notifyListeners();
  }

  /// @brief 商品追加画面で1個あたり容量の入力値が変更された際に容量を更新する
  /// @param v 容量を表す入力文字列
  void setVolume(String v) {
    volume = double.tryParse(v) ?? 1.0;
    notifyListeners();
  }

  /// @brief 商品追加画面で単位選択が変更された際に単位を更新する
  /// @param v 選択された単位文字列
  void setUnit(String v) {
    unit = v;
    notifyListeners();
  }

  /// @brief 商品追加フォームの入力内容（商品名・メモ・数量・容量）を初期値にリセットする
  void resetFields() {
    itemName = '';
    note = '';
    quantity = 0;
    volume = 0;
    notifyListeners();
  }

  /// @brief 商品追加画面でメモ欄が変更された際にメモ文字列を保持する
  /// @param v 入力されたメモ文字列
  void setNote(String v) {
    note = v;
  }

  /// @brief 商品追加画面で商品名欄が変更された際に商品名を保持する
  /// @param v 入力された商品名文字列
  void setItemName(String v) {
    itemName = v;
  }

  /// @brief 商品追加画面で保存ボタンを押した際に入力内容から在庫を新規登録する
  /// @return 非同期処理の完了を表す Future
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

  /// @brief 画面破棄時などにカテゴリ・品種のストリーム購読を解除する
  void disposeSubscriptions() {
    _catSub?.cancel();
    _typeSub?.cancel();
  }
}
