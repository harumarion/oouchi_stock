import 'package:flutter/material.dart';
import 'package:oouchi_stock/presentation/pages/settings_page.dart';
import 'package:oouchi_stock/domain/entities/category.dart';
import 'package:oouchi_stock/i18n/app_localizations.dart';

/// @brief 画面右上のAppBarメニューから設定画面を開くためのボタンウィジェット
///
/// 画面名: ホーム・在庫一覧・買い物リスト・セール情報・価格管理などのメイン画面共通
/// ポップアップメニューの「設定」選択時に SettingsPage へ遷移する
class SettingsMenuButton extends StatelessWidget {
  /// categories: 設定画面に渡すカテゴリ一覧
  final List<Category> categories;

  /// onCategoriesChanged: カテゴリ更新時のコールバック
  final ValueChanged<List<Category>> onCategoriesChanged;

  /// onLocaleChanged: 言語変更時のコールバック
  final ValueChanged<Locale> onLocaleChanged;

  /// onConditionChanged: 買い物予報条件更新時のコールバック
  final VoidCallback onConditionChanged;

  /// @brief SettingsMenuButton のコンストラクタ
  /// @param key ウィジェットキー
  /// @param categories 現在のカテゴリ一覧
  /// @param onCategoriesChanged カテゴリ一覧変更時のコールバック
  /// @param onLocaleChanged 表示言語変更時のコールバック
  /// @param onConditionChanged 買い物予報条件変更時のコールバック
  const SettingsMenuButton({
    super.key,
    required this.categories,
    required this.onCategoriesChanged,
    required this.onLocaleChanged,
    required this.onConditionChanged,
  });

  /// @brief 設定画面遷移用ポップアップメニューボタンを構築する
  /// @param context ビルドコンテキスト
  /// @return 設定メニューを持つ PopupMenuButton<String> ウィジェット
  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      onSelected: (value) {
        if (value == 'settings') {
          // 設定画面を開く
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => SettingsPage(
                categories: categories,
                onChanged: onCategoriesChanged,
                onLocaleChanged: onLocaleChanged,
                onConditionChanged: onConditionChanged,
              ),
            ),
          );
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'settings',
          child: Text(
            AppLocalizations.of(context)!.settings,
            // メニュー項目にはカードタイトルと同じフォントを使用
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
      ],
    );
  }
}
