import 'package:flutter/material.dart';
import 'package:oouchi_stock/i18n/app_localizations.dart';
import 'package:oouchi_stock/presentation/viewmodels/edit_category_viewmodel.dart';

import 'package:oouchi_stock/domain/entities/category.dart';

/// @brief カテゴリ編集画面（EditCategoryPage）
///
/// 画面名: カテゴリ編集画面
/// 選択されたカテゴリの名前を変更して保存する
class EditCategoryPage extends StatefulWidget {
  /// category: 編集対象のカテゴリエンティティ
  final Category category;

  /// @brief EditCategoryPage のコンストラクタ
  /// @param key ウィジェットキー
  /// @param category 編集対象のカテゴリ
  const EditCategoryPage({super.key, required this.category});

  /// @brief カテゴリ編集画面の状態管理クラスを生成する
  /// @return 生成された _EditCategoryPageState インスタンス
  @override
  State<EditCategoryPage> createState() => _EditCategoryPageState();
}

/// @brief EditCategoryPage の状態管理クラス
///
/// カテゴリ名の入力変更および保存ボタン押下時の更新処理を制御する
class _EditCategoryPageState extends State<EditCategoryPage> {
  /// _viewModel: 画面状態を管理する ViewModel
  late final EditCategoryViewModel _viewModel;

  /// @brief 画面初期化時に編集用 ViewModel を生成しリスナーを登録する
  @override
  void initState() {
    super.initState();
    _viewModel = EditCategoryViewModel(widget.category);
    _viewModel.addListener(() {
      if (mounted) setState(() {});
    });
  }

  /// @brief カテゴリ編集画面のUIを構築する
  /// @param context ビルドコンテキスト
  /// @return カテゴリ名入力フォームと保存ボタンを含む Scaffold ウィジェット
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.categoryEditTitle)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _viewModel.formKey,
          child: Column(
            children: [
              TextFormField(
                initialValue: _viewModel.name,
                decoration: InputDecoration(labelText: AppLocalizations.of(context)!.categoryName),
                onChanged: (v) => _viewModel.name = v,
                validator: (v) => v == null || v.isEmpty ? AppLocalizations.of(context)!.required : null,
              ),
              const SizedBox(height: 24),
              // 保存ボタンをタップしたときにカテゴリ名を更新
              ElevatedButton(
                onPressed: () {
                  if (_viewModel.formKey.currentState!.validate()) {
                    () async {
                      try {
                        await _viewModel.save();
                        if (!mounted) return;
                        await ScaffoldMessenger.of(context)
                            .showSnackBar(SnackBar(content: Text(AppLocalizations.of(context)!.saved)))
                            .closed;
                        if (mounted) Navigator.pop(context, _viewModel.name);
                      } catch (_) {
                        if (mounted) {
                          ScaffoldMessenger.of(context)
                              .showSnackBar(SnackBar(content: Text(AppLocalizations.of(context)!.saveFailed)));
                        }
                      }
                    }();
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
