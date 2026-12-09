// Flutter の基本ウィジェットとステート管理を使用
import 'package:flutter/material.dart';

import 'package:oouchi_stock/domain/entities/category.dart';
import 'package:oouchi_stock/domain/usecases/update_category.dart';
import 'package:oouchi_stock/core/di/dependency_factory.dart';

/// カテゴリ編集画面の状態を管理する ViewModel
class EditCategoryViewModel extends ChangeNotifier {
  /// カテゴリ更新ユースケース（カテゴリ編集画面の保存処理で利用）
  final UpdateCategory _usecase =
      DependencyFactory.instance.createUpdateCategory();

  /// フォームキー
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  /// 編集対象カテゴリ
  final Category original;

  /// カテゴリ名
  String name;

  EditCategoryViewModel(this.original)
      : name = original.name;

  /// 入力値を保存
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
