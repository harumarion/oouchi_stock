import 'dart:math';
// Flutter の基本ウィジェットとステート管理を使用
import 'package:flutter/material.dart';

import 'package:oouchi_stock/domain/entities/category.dart';
import 'package:oouchi_stock/domain/usecases/add_category.dart';
import 'package:oouchi_stock/core/di/dependency_factory.dart';

/// @brief カテゴリ追加画面（AddCategoryPage）の状態を管理する ViewModel
///
/// カテゴリの入力フォーム状態（名前・色）の保持および新規登録処理を担当する。
class AddCategoryViewModel extends ChangeNotifier {
  /// _usecase: カテゴリ追加ユースケース（カテゴリ追加画面の保存処理で利用）
  final AddCategory _usecase =
      DependencyFactory.instance.createAddCategory();

  /// formKey: カテゴリ追加フォームのバリデーション用キー
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  /// name: 入力中のカテゴリ名
  String name = '';

  /// color: 選択中のカテゴリカラー
  Color? color;

  /// colors: カテゴリ色選択UIで提示する選択候補の色一覧
  final List<Color> colors = [
    Colors.red,
    Colors.green,
    Colors.blue,
    Colors.orange,
    Colors.purple,
    Colors.brown,
    Colors.pink,
    Colors.cyan,
  ];

  /// @brief カテゴリ追加画面用の ViewModel を生成する
  AddCategoryViewModel();

  /// @brief カテゴリ追加画面で保存ボタンを押した際に入力中のカテゴリを保存する
  /// @return 非同期処理の完了を表す Future
  Future<void> save() async {
    final category = Category(
      id: Random().nextInt(0xffffffff),
      name: name,
      createdAt: DateTime.now(),
      color: color == null
          ? null
          : '#${color!.value.toRadixString(16).padLeft(8, '0').substring(2)}',
    );
    await _usecase(category);
  }
}
