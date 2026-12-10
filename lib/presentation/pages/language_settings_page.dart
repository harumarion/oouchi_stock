import 'package:flutter/material.dart';
import 'package:oouchi_stock/i18n/app_localizations.dart';

/// @brief 言語設定画面（LanguageSettingsPage）
///
/// 画面名: 言語設定画面
/// アプリがサポートする言語一覧をラジオボタンで表示し、選択イベントでロケール変更を通知する
class LanguageSettingsPage extends StatelessWidget {
  /// current: 現在設定されているロケール
  final Locale current;

  /// onSelected: 新しい言語が選択されたときに呼ばれるコールバック
  final ValueChanged<Locale> onSelected;

  /// @brief LanguageSettingsPage のコンストラクタ
  /// @param key ウィジェットキー
  /// @param current 現在のロケール
  /// @param onSelected 言語選択時のコールバック
  const LanguageSettingsPage({
    super.key,
    required this.current,
    required this.onSelected,
  });

  /// @brief ロケールに対応するローカライズ済み言語表示名を返す
  /// @param context ビルドコンテキスト
  /// @param locale 表示名を取得するロケール
  /// @return 言語の表示名文字列
  String _name(BuildContext context, Locale locale) {
    switch (locale.languageCode) {
      case 'ja':
        return AppLocalizations.of(context)!.japanese;
      case 'en':
        return AppLocalizations.of(context)!.english;
      default:
        return locale.toString();
    }
  }

  /// @brief 言語設定画面のUIを構築する
  /// @param context ビルドコンテキスト
  /// @return サポート言語の RadioListTile 一覧を含む Scaffold ウィジェット
  @override
  Widget build(BuildContext context) {
    final locales = AppLocalizations.supportedLocales;
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.language)),
      body: ListView(
        children: [
          for (final l in locales)
            RadioListTile<Locale>(
              value: l,
              groupValue: current,
              title: Text(_name(context, l)),
              onChanged: (value) {
                if (value != null) {
                  onSelected(value);
                  Navigator.pop(context);
                }
              },
            ),
        ],
      ),
    );
  }
}
