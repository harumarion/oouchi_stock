import 'dart:async';
// Flutter の基本ウィジェットとステート管理を使用
import 'package:flutter/material.dart';
import 'package:oouchi_stock/core/di/dependency_factory.dart';
import 'package:oouchi_stock/domain/entities/category.dart';
import 'package:oouchi_stock/domain/entities/inventory.dart';
import 'package:oouchi_stock/domain/entities/item_type.dart';
import 'package:oouchi_stock/domain/usecases/update_inventory.dart';
import 'package:oouchi_stock/domain/usecases/watch_categories.dart';
import 'package:oouchi_stock/domain/usecases/watch_item_types.dart';
// アプリ共通の定数を利用
import 'package:oouchi_stock/core/utils/constants.dart';
import 'package:oouchi_stock/presentation/viewmodels/inventory_form_viewmodel.dart';

/// @brief 在庫編集画面（EditInventoryPage）の状態を管理する ViewModel
///
/// 商品編集フォームの初期値ロード、カテゴリ・品種の監視、および在庫情報の更新処理を担当する。
class EditInventoryViewModel extends ChangeNotifier
    implements InventoryFormViewModel {
  /// _usecase: 在庫更新ユースケース（在庫編集画面で保存ボタンを押した際に実行）
  final UpdateInventory _usecase =
      DependencyFactory.instance.createUpdateInventory();

  /// _watchCategories: カテゴリ一覧を監視するユースケース
  final WatchCategories _watchCategories =
      DependencyFactory.instance.createWatchCategories();

  /// _watchItemTypes: 品種一覧を監視するユースケース
  final WatchItemTypes _watchItemTypes =
      DependencyFactory.instance.createWatchItemTypes();

  /// formKey: 在庫編集フォームのバリデーション用キー
  @override
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  /// id: 編集対象の在庫 ID
  String id = '';

  /// itemName: 編集中の商品名
  @override
  String itemName = '';

  /// category: 選択中のカテゴリ
  @override
  Category? category;

  /// itemType: 選択中の品種
  @override
  String itemType = '';

  /// quantity: 編集対象の在庫数量
  double quantity = 0;

  /// volume: 編集中の1個あたり容量
  @override
  double volume = 0;

  /// unit: 選択中の単位（初期の単位を定数から取得）
  @override
  String unit = defaultUnits.first;

  /// note: 編集中のメモ
  @override
  String note = '';

  /// categories: 選択可能なカテゴリ一覧
  @override
  List<Category> categories = [];

  /// categoriesLoaded: カテゴリ一覧の読み込みが完了したかどうか
  bool categoriesLoaded = false;

  /// _catSub: カテゴリ一覧ストリームの購読オブジェクト
  StreamSubscription<List<Category>>? _catSub;

  /// typesMap: カテゴリ名をキー、品種名リストを値とするマップ
  @override
  Map<String, List<String>> typesMap = {};

  /// _typeSub: 品種一覧ストリームの購読オブジェクト
  StreamSubscription<List<ItemType>>? _typeSub;

  /// typesLoaded: Firestore から品種リストを受信済みかどうか
  bool typesLoaded = false;

  /// units: 入力フォームで選択可能な単位一覧（ミリリットル、グラム、キログラムも含めた選択肢を定数から生成）
  @override
  final List<String> units = List.from(defaultUnits);

  /// @brief 在庫編集画面用の ViewModel を生成する
  EditInventoryViewModel();

  /// @brief 在庫編集画面の初期表示時に対象商品の値を設定し、カテゴリと品種の監視を開始する
  /// @param id 編集対象の在庫 ID
  /// @param itemName 初期商品名
  /// @param category 初期カテゴリ
  /// @param itemType 初期品種
  /// @param quantity 初期数量
  /// @param volume 初期容量
  /// @param unit 初期単位
  /// @param note 初期メモ
  /// @param initialCategories 呼び出し元から引き継ぐカテゴリ一覧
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

  /// @brief 在庫編集画面でカテゴリ選択を変更した際に選択中カテゴリと品種を更新する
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

  /// @brief 在庫編集画面で品種選択を変更した際に品種を更新する
  /// @param value 新しく選択された品種名
  void changeItemType(String value) {
    itemType = value;
    notifyListeners();
  }

  /// @brief 在庫編集画面で1個あたり容量の入力値が変更された際に容量を更新する
  /// @param value 容量を表す入力文字列
  void setVolume(String value) {
    final v = double.tryParse(value) ?? 0;
    volume = v;
    notifyListeners();
  }

  /// @brief 在庫編集画面で単位選択が変更された際に単位を更新する
  /// @param value 選択された単位文字列
  void setUnit(String value) {
    unit = value;
    notifyListeners();
  }

  /// @brief 在庫編集画面でメモ欄が変更された際にメモ文字列を保持する
  /// @param value 入力されたメモ文字列
  void setNote(String value) {
    note = value;
  }

  /// @brief 在庫編集画面で商品名欄が変更された際に商品名を保持する
  /// @param value 入力された商品名文字列
  void setItemName(String value) {
    itemName = value;
  }

  /// @brief 在庫編集画面で保存ボタンを押した際に編集内容で在庫情報を更新する
  /// @return 非同期処理の完了を表す Future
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

  /// @brief 画面破棄時などにカテゴリ・品種のストリーム購読を解除する
  void disposeSubscriptions() {
    _catSub?.cancel();
    _typeSub?.cancel();
  }
}
