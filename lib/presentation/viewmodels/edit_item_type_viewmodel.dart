// Flutter の基本ウィジェットとステート管理を使用
import 'package:flutter/material.dart';

import 'package:oouchi_stock/domain/entities/item_type.dart';
import 'package:oouchi_stock/domain/entities/category.dart';
import 'package:oouchi_stock/domain/usecases/update_item_type.dart';
import 'package:oouchi_stock/core/di/dependency_factory.dart';

/// @brief 品種編集画面（EditItemTypePage）の状態を管理する ViewModel
///
/// 編集対象品種の名称および紐づくカテゴリの変更状態を保持し、更新処理を担当する。
class EditItemTypeViewModel extends ChangeNotifier {
  /// _usecase: 品種更新ユースケース（アイテム種別設定画面で保存ボタンを押した際に呼ぶユースケース）
  final UpdateItemType _usecase =
      DependencyFactory.instance.createUpdateItemType();

  /// formKey: 品種編集フォームのバリデーション用キー
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  /// original: 編集対象の元品種エンティティ
  final ItemType original;

  /// name: 編集中の品種名
  String name;

  /// category: 選択中のカテゴリ
  Category? category;

  /// categories: 選択可能なカテゴリ一覧
  final List<Category> categories;

  /// @brief 編集対象品種とカテゴリ一覧を受け取り、初期値を設定して ViewModel を生成する
  /// @param original 編集対象の品種エンティティ
  /// @param categories 選択可能なカテゴリ一覧
  EditItemTypeViewModel(this.original, this.categories)
      : name = original.name {
    if (categories.isNotEmpty) {
      category = categories.firstWhere(
        (c) => c.name == original.category,
        orElse: () => categories.first,
      );
    }
  }

  /// @brief 品種編集画面で保存ボタンを押した際に変更内容を保存する
  /// @return 非同期処理の完了を表す Future
  Future<void> save() async {
    final updated = ItemType(
      id: original.id,
      category: category?.name ?? '',
      name: name,
      createdAt: original.createdAt,
    );
    await _usecase(updated);
  }
}
