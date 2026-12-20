import 'package:flutter/material.dart';
import 'package:oouchi_stock/presentation/viewmodels/add_item_type_viewmodel.dart';

import 'package:oouchi_stock/domain/entities/category.dart';
import 'package:oouchi_stock/i18n/app_localizations.dart';

/// @brief 品種追加画面（AddItemTypePage）
///
/// 画面名: 品種追加画面
/// 新しい品種名と紐づくカテゴリを選択し、保存ボタン押下で登録する
class AddItemTypePage extends StatefulWidget {
  /// categories: ドロップダウン選択肢に表示するカテゴリ一覧
  final List<Category> categories;

  /// @brief AddItemTypePage のコンストラクタ
  /// @param key ウィジェットキー
  /// @param categories 紐づけ先のカテゴリ一覧
  const AddItemTypePage({super.key, required this.categories});

  /// @brief 品種追加画面の状態管理クラスを生成する
  /// @return 生成された _AddItemTypePageState インスタンス
  @override
  State<AddItemTypePage> createState() => _AddItemTypePageState();
}

/// @brief AddItemTypePage の状態管理クラス
///
/// 品種名入力・カテゴリ選択・保存ボタン押下時の登録イベントを管理する
class _AddItemTypePageState extends State<AddItemTypePage> {
  /// _viewModel: 画面状態を管理する ViewModel
  late final AddItemTypeViewModel _viewModel;

  /// @brief 画面初期化時に ViewModel を生成して変更リスナーを登録する
  @override
  void initState() {
    super.initState();
    _viewModel = AddItemTypeViewModel(widget.categories);
    _viewModel.addListener(() {
      if (mounted) setState(() {});
    });
  }

  /// @brief 画面破棄時に ViewModel を解放する
  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  /// @brief 品種追加画面のUIを構築する
  /// @param context ビルドコンテキスト
  /// @return 品種入力フォームと保存ボタンを含む Scaffold ウィジェット
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.itemTypeAddTitle)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _viewModel.formKey,
          child: Column(
            children: [
              TextFormField(
                decoration: InputDecoration(labelText: AppLocalizations.of(context)!.itemType),
                onChanged: (v) => _viewModel.name = v,
                validator: (v) => v == null || v.isEmpty ? AppLocalizations.of(context)!.required : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<Category>(
                decoration: InputDecoration(labelText: AppLocalizations.of(context)!.category),
                value: _viewModel.category,
                items: _viewModel.categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c.name)))
                    .toList(),
                onChanged: (v) => setState(() => _viewModel.category = v),
              ),
              const SizedBox(height: 24),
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
                      debugPrint('品種保存失敗: $e');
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
