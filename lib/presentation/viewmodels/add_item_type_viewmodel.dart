import 'dart:math';
// Flutter の基本ウィジェットとステート管理を使用
import 'package:flutter/material.dart';

import 'package:oouchi_stock/domain/entities/category.dart';
import 'package:oouchi_stock/domain/entities/item_type.dart';
import 'package:oouchi_stock/domain/usecases/add_item_type.dart';
import 'package:oouchi_stock/core/di/dependency_factory.dart';

/// @brief 品種追加画面（AddItemTypePage）の状態を管理する ViewModel
///
/// 品種名および紐づくカテゴリの入力状態を管理し、新規登録処理を担当する。
class AddItemTypeViewModel extends ChangeNotifier {
  /// _usecase: 品種追加ユースケース（品種追加画面の保存処理で利用）
  final AddItemType _usecase =
      DependencyFactory.instance.createAddItemType();

  /// formKey: 品種追加フォームのバリデーション用キー
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  /// name: 入力中の品種名
  String name = '';

  /// category: 選択中のカテゴリ
  Category? category;

  /// categories: 選択可能なカテゴリ一覧
  final List<Category> categories;

  /// @brief 品種追加画面用の ViewModel を生成し、先頭カテゴリを初期選択する
  /// @param categories ドロップダウンに表示するカテゴリ一覧
  AddItemTypeViewModel(this.categories) {
    if (categories.isNotEmpty) category = categories.first;
  }

  /// @brief 品種追加画面で保存ボタンを押した際に入力中の品種を保存する
  /// @return 非同期処理の完了を表す Future
  Future<void> save() async {
    final itemType = ItemType(
      id: Random().nextInt(0xffffffff),
      category: category?.name ?? '',
      name: name,
      createdAt: DateTime.now(),
    );
    await _usecase(itemType);
  }
}
