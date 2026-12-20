import 'package:flutter/material.dart';
import 'package:oouchi_stock/i18n/app_localizations.dart';

import 'package:oouchi_stock/presentation/viewmodels/add_category_viewmodel.dart';
import 'package:oouchi_stock/presentation/widgets/color_picker.dart';

/// @brief カテゴリ追加画面（AddCategoryPage）
///
/// 画面名: カテゴリ追加画面
/// 入力されたカテゴリ名および選択カラーを Firestore の `categories` コレクションに保存する
class AddCategoryPage extends StatefulWidget {
  /// @brief AddCategoryPage のコンストラクタ
  /// @param key ウィジェットキー
  const AddCategoryPage({super.key});

  /// @brief カテゴリ追加画面の状態管理クラスを生成する
  /// @return 生成された _AddCategoryPageState インスタンス
  @override
  State<AddCategoryPage> createState() => _AddCategoryPageState();
}

/// @brief AddCategoryPage の状態管理クラス
///
/// カテゴリ名入力・カラー選択・保存ボタン押下時のバリデーションおよび保存処理を制御する
class _AddCategoryPageState extends State<AddCategoryPage> {
  /// _viewModel: 画面状態を管理する ViewModel
  late final AddCategoryViewModel _viewModel;

  /// @brief 画面初期化時に ViewModel を生成し変更リスナーを登録する
  @override
  void initState() {
    super.initState();
    _viewModel = AddCategoryViewModel();
    _viewModel.addListener(() {
      if (mounted) setState(() {});
    });
  }

  /// @brief 画面破棄時に ViewModel のリソースを解放する
  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  /// @brief カテゴリ追加画面のUIを構築する
  /// @param context ビルドコンテキスト
  /// @return カテゴリ名入力・カラーピッカー・保存ボタンを含む Scaffold ウィジェット
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.categoryAddTitle)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _viewModel.formKey,
          child: Column(
            children: [
              TextFormField(
                decoration: InputDecoration(labelText: AppLocalizations.of(context)!.categoryName),
                onChanged: (v) => _viewModel.name = v,
                validator: (v) => v == null || v.isEmpty ? AppLocalizations.of(context)!.required : null,
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(AppLocalizations.of(context)!.selectColor),
              ),
              // 共通ウィジェットで色を選択
              ColorPicker(
                colors: _viewModel.colors,
                selected: _viewModel.color,
                onSelected: (c) => setState(() => _viewModel.color = c),
              ),
              const SizedBox(height: 24),
              // 保存ボタンをタップしたときの処理
              ElevatedButton(
                onPressed: () async {
                  if (_viewModel.formKey.currentState!.validate()) {
                    try {
                      await _viewModel.save();
                      if (!mounted) return;
                      await ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text(AppLocalizations.of(context)!.saved)))
                          .closed;
                      if (mounted) Navigator.pop(context);
                    } catch (e) {
                      debugPrint('カテゴリ保存失敗: $e');
                      if (mounted) {
                        ScaffoldMessenger.of(context)
                            .showSnackBar(SnackBar(content: Text(AppLocalizations.of(context)!.saveFailed)));
                      }
                    }
                  }
                },
                child: Text(AppLocalizations.of(context)!.save),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
