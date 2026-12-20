import 'package:flutter/material.dart';
import 'package:oouchi_stock/i18n/app_localizations.dart';

/// @brief 検索バーと並び替えメニューをまとめた共通ウィジェット
///
/// 画面名: 在庫一覧画面・セール情報画面など一覧共通コンポーネント
/// キーワード検索入力・ソート条件ドロップダウン・期限切れ表示スイッチのイベントを提供する
class SearchSortRow extends StatelessWidget {
  /// controller: 検索テキストフィールドのコントローラ
  final TextEditingController controller;

  /// onSearchChanged: 検索文字変更時のコールバック
  final ValueChanged<String> onSearchChanged;

  /// sortValue: 現在選択中の並び替えキー
  final String sortValue;

  /// onSortChanged: 並び替え条件変更時のコールバック
  final ValueChanged<String?> onSortChanged;

  /// items: 並び替えドロップダウンの選択肢一覧
  final List<DropdownMenuItem<String>> items;

  /// showExpiredSwitch: 期限切れ表示スイッチを表示するかどうか
  final bool showExpiredSwitch;

  /// showExpired: 期限切れアイテムを表示中かどうかのフラグ
  final bool showExpired;

  /// onShowExpiredChanged: 期限切れ表示スイッチ切り替え時のコールバック
  final ValueChanged<bool>? onShowExpiredChanged;

  /// @brief SearchSortRow のコンストラクタ
  /// @param key ウィジェットキー
  /// @param controller 検索テキスト用コントローラ
  /// @param onSearchChanged 検索キーワード変更時の処理
  /// @param sortValue 現在のソート選択値
  /// @param onSortChanged ソート変更時の処理
  /// @param items ソート選択肢リスト
  /// @param showExpiredSwitch 期限切れスイッチを表示する場合 true
  /// @param showExpired 期限切れ表示の現在値
  /// @param onShowExpiredChanged 期限切れスイッチ変更時の処理
  const SearchSortRow({
    super.key,
    required this.controller,
    required this.onSearchChanged,
    required this.sortValue,
    required this.onSortChanged,
    required this.items,
    this.showExpiredSwitch = false,
    this.showExpired = false,
    this.onShowExpiredChanged,
  });

  /// @brief 検索バーと並び替え行のウィジェットを構築する
  /// @param context ビルドコンテキスト
  /// @return 検索入力・並び替えドロップダウン・任意スイッチを並べた Row ウィジェット
  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            decoration: InputDecoration(labelText: loc.searchHint),
            onChanged: onSearchChanged,
          ),
        ),
        const SizedBox(width: 8),
        DropdownButton<String>(
          value: sortValue,
          onChanged: onSortChanged,
          items: items,
        ),
        if (showExpiredSwitch) ...[
          const SizedBox(width: 8),
          Row(
            children: [
              Text(loc.showExpired),
              Switch(
                value: showExpired,
                onChanged: onShowExpiredChanged,
              ),
            ],
          ),
        ],
      ],
    );
  }
}
