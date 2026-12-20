import 'package:flutter/material.dart';
import 'package:oouchi_stock/domain/entities/item_type.dart';
import 'package:oouchi_stock/domain/entities/category.dart';
import 'package:oouchi_stock/i18n/app_localizations.dart';
import 'package:oouchi_stock/presentation/viewmodels/edit_item_type_viewmodel.dart';

/// @brief 品種（アイテム種別）を編集する画面（EditItemTypePage）
///
/// 画面名: 品種編集画面
/// 既存の品種名および紐づくカテゴリを変更し、保存ボタン押下で更新する
class EditItemTypePage extends StatefulWidget {
  /// itemType: 編集対象の品種エンティティ
  final ItemType itemType;

  /// categories: ドロップダウン選択肢に表示するカテゴリ一覧
  final List<Category> categories;

  /// @brief EditItemTypePage のコンストラクタ
  /// @param key ウィジェットキー
  /// @param itemType 編集対象の品種
  /// @param categories カテゴリ一覧
  const EditItemTypePage({
    super.key,
    required this.itemType,
    required this.categories,
  });

  /// @brief 品種編集画面の状態管理クラスを生成する
  /// @return 生成された _EditItemTypePageState インスタンス
  @override
  State<EditItemTypePage> createState() => _EditItemTypePageState();
}

/// @brief EditItemTypePage の状態管理クラス
///
/// 品種名・カテゴリの編集および保存ボタン押下時の更新処理を制御する
class _EditItemTypePageState extends State<EditItemTypePage> {
  /// _viewModel: 画面状態を管理する ViewModel
  late final EditItemTypeViewModel _viewModel;

  /// @brief 画面初期化時に編集用 ViewModel を生成して変更リスナーを登録する
  @override
  void initState() {
    super.initState();
    _viewModel = EditItemTypeViewModel(
      widget.itemType,
      widget.categories,
    );
    _viewModel.addListener(() {
      if (mounted) setState(() {});
    });
  }

  /// @brief 保存ボタン押下時に品種更新を実行し結果を通知して画面を閉じる
  /// @return 保存処理完了を表す Future
  Future<void> _save() async {
    try {
      await _viewModel.save();
      if (!mounted) return;
      await ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(AppLocalizations.of(context)!.saved)))
          .closed;
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(AppLocalizations.of(context)!.saveFailed)));
      }
    }
  }

  /// @brief 品種編集画面のUIを構築する
  /// @param context ビルドコンテキスト
  /// @return 品種入力フォームと保存ボタンを含む Scaffold ウィジェット
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.itemTypeEditTitle)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _viewModel.formKey,
          child: Column(
            children: [
              TextFormField(
                initialValue: _viewModel.name,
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
              // 保存ボタンをタップしたときにアイテム種別を更新
              ElevatedButton(
                onPressed: () {
                  if (_viewModel.formKey.currentState!.validate()) {
                    _save();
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
