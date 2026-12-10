import 'package:flutter/material.dart';
import 'package:oouchi_stock/domain/entities/category.dart';

/// @brief 在庫追加・編集フォームで必要となるフィールドをまとめたインターフェース
///
/// 商品登録・編集画面で共通利用される入力項目および更新操作の契約を定義する。
abstract class InventoryFormViewModel {
  /// @brief フォーム全体のバリデーションに用いるキーを取得する
  /// @return FormState 用の GlobalKey
  GlobalKey<FormState> get formKey;

  /// @brief 選択可能なカテゴリ一覧を取得する
  /// @return カテゴリ一覧
  List<Category> get categories;

  /// @brief カテゴリ名をキーとした品種一覧マップを取得する
  /// @return カテゴリ別品種マップ
  Map<String, List<String>> get typesMap;

  /// @brief 現在選択中のカテゴリを取得する
  /// @return 選択中カテゴリ（未選択時は null）
  Category? get category;

  /// @brief 入力中の商品名を取得する
  /// @return 商品名
  String get itemName;

  /// @brief 現在選択中の品種名を取得する
  /// @return 品種名
  String get itemType;

  /// @brief 入力中の1個あたり容量を取得する
  /// @return 容量
  double get volume;

  /// @brief 現在選択中の単位を取得する
  /// @return 単位文字列
  String get unit;

  /// @brief 入力中のメモを取得する
  /// @return メモ文字列
  String get note;

  /// @brief 選択可能な単位一覧を取得する
  /// @return 単位一覧
  List<String> get units;

  /// @brief 商品名入力時の値更新処理
  /// @param v 入力された商品名
  void setItemName(String v);

  /// @brief カテゴリ選択変更時の値更新処理
  /// @param value 選択されたカテゴリ
  void changeCategory(Category value);

  /// @brief 品種選択変更時の値更新処理
  /// @param value 選択された品種名
  void changeItemType(String value);

  /// @brief 容量入力時の値更新処理
  /// @param value 容量を表す文字列
  void setVolume(String value);

  /// @brief 単位選択変更時の値更新処理
  /// @param value 選択された単位文字列
  void setUnit(String value);

  /// @brief メモ入力時の値更新処理
  /// @param value 入力されたメモ文字列
  void setNote(String value);
}
