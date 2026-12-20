import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// @brief 汎用の数値入力フォームフィールドウィジェット
///
/// 画面名: 各種設定画面・セール価格入力・在庫数量変更ダイアログなど
/// 小数点を含む数値キーボード表示および入力文字制限を提供する
class NumberTextFormField extends StatelessWidget {
  /// label: 入力フィールドのラベルテキスト
  final String label;

  /// initial: 初期表示テキスト
  final String initial;

  /// onChanged: 入力値変更時のコールバック
  final ValueChanged<String> onChanged;

  /// validator: 入力値バリデーション処理
  final FormFieldValidator<String>? validator;

  /// @brief NumberTextFormField のコンストラクタ
  /// @param key ウィジェットキー
  /// @param label フィールドラベル
  /// @param onChanged テキスト変更時のコールバック
  /// @param initial 初期値文字列
  /// @param validator バリデータ関数（任意）
  const NumberTextFormField({
    super.key,
    required this.label,
    required this.onChanged,
    this.initial = '',
    this.validator,
  });

  /// @brief 数値専用の TextFormField を構築する
  /// @param context ビルドコンテキスト
  /// @return 数値入力制限付きの TextFormField ウィジェット
  @override
  Widget build(BuildContext context) {
    return TextFormField(
      initialValue: initial,
      decoration: InputDecoration(labelText: label),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
      onChanged: onChanged,
      validator: validator,
    );
  }
}
