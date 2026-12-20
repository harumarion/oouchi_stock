// Flutter の基本ウィジェットとステート管理を使用
import 'package:flutter/material.dart';

import 'package:oouchi_stock/domain/entities/category.dart';
import 'package:oouchi_stock/domain/usecases/update_category.dart';
import 'package:oouchi_stock/core/di/dependency_factory.dart';

/// @brief カテゴリ編集画面（EditCategoryPage）の状態を管理する ViewModel
///
/// 編集対象カテゴリの変更後の名称保持および更新処理を担当する。
class EditCategoryViewModel extends ChangeNotifier {
  /// _usecase: カテゴリ更新ユースケース（カテゴリ編集画面の保存処理で利用）
  final UpdateCategory _usecase =
      DependencyFactory.instance.createUpdateCategory();

  /// formKey: カテゴリ編集フォームのバリデーション用キー
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  /// original: 編集対象の元カテゴリエンティティ
  final Category original;

  /// name: 編集中のカテゴリ名
  String name;

  /// @brief 編集対象カテゴリを受け取り ViewModel を初期化する
  /// @param original 編集対象のカテゴリエンティティ
  EditCategoryViewModel(this.original)
      : name = original.name;

  /// @brief カテゴリ編集画面で保存ボタンを押した際に変更内容を保存する
  /// @return 非同期処理の完了を表す Future
  Future<void> save() async {
    final updated = Category(
      id: original.id,
      name: name,
      createdAt: original.createdAt,
      // 色は編集不可のため元の値を保持
      color: original.color,
    );
    await _usecase(updated);
  }
}
