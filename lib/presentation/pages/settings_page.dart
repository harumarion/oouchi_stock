import 'package:flutter/material.dart';
import 'package:oouchi_stock/i18n/app_localizations.dart';
import 'package:oouchi_stock/presentation/pages/category_settings_page.dart';
import 'package:oouchi_stock/presentation/pages/item_type_settings_page.dart';
import 'package:oouchi_stock/presentation/pages/language_settings_page.dart';
import 'package:oouchi_stock/presentation/pages/buy_list_condition_settings_page.dart';
import 'package:oouchi_stock/presentation/pages/purchase_decision_settings_page.dart';
import 'package:intl/intl.dart';
import 'package:oouchi_stock/presentation/viewmodels/settings_viewmodel.dart';
import 'package:oouchi_stock/domain/entities/category.dart';

/// @brief 設定画面（SettingsPage）
///
/// 画面名: 設定画面
/// カテゴリ設定・品種設定・言語設定・買い物予報条件設定・購入判定設定への画面遷移、広告表示切り替え、およびバックアップ・復元機能を提供する
class SettingsPage extends StatefulWidget {
  /// categories: 各設定画面へ引き継ぐ現在のカテゴリ一覧
  final List<Category> categories;

  /// onChanged: カテゴリ設定変更時のコールバック
  final ValueChanged<List<Category>> onChanged;

  /// onLocaleChanged: 表示言語変更時のコールバック
  final ValueChanged<Locale> onLocaleChanged;

  /// onConditionChanged: 買い物予報条件変更時のコールバック
  final VoidCallback onConditionChanged;

  /// @brief SettingsPage のコンストラクタ
  /// @param key ウィジェットキー
  /// @param categories カテゴリ一覧
  /// @param onChanged カテゴリ更新時コールバック
  /// @param onLocaleChanged 言語更新時コールバック
  /// @param onConditionChanged 予報条件更新時コールバック
  const SettingsPage({
    super.key,
    required this.categories,
    required this.onChanged,
    required this.onLocaleChanged,
    required this.onConditionChanged,
  });

  /// @brief 設定画面の状態管理クラスを生成する
  /// @return 生成された _SettingsPageState インスタンス
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

/// @brief SettingsPage の状態管理クラス
///
/// 広告設定・バックアップ/復元処理を行う ViewModel の管理と確認ダイアログ・結果通知を制御する
class _SettingsPageState extends State<SettingsPage> {
  /// _viewModel: 広告設定・バックアップ/復元状態を管理する ViewModel
  late final SettingsViewModel _viewModel;

  /// @brief 画面初期化時に ViewModel を生成して変更リスナーを登録する
  @override
  void initState() {
    super.initState();
    _viewModel = SettingsViewModel()
      ..addListener(() { if (mounted) setState(() {}); });
  }

  /// @brief 画面破棄時に ViewModel のリソースを解放する
  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  /// @brief バックアップボタン押下時に確認ダイアログを表示し、承認後にバックアップを実行して結果を通知する
  /// @return バックアップ処理完了を表す Future
  Future<void> _backup() async {
    final loc = AppLocalizations.of(context)!;
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        content: Text(loc.backupConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(loc.cancel)),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(loc.ok)),
        ],
      ),
    );
    if (result != true) return;
    await _viewModel.backup();
    if (!mounted) return;
    final backupTime = _viewModel.backupTime;
    if (backupTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc.noBackupData)),
      );
      return;
    }
    final time = DateFormat('yyyy/MM/dd HH:mm').format(backupTime);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(loc.backupDoneWithTime(time))),
    );
  }

  /// @brief 復元ボタン押下時に確認ダイアログを表示し、承認後にバックアップからデータを復元する
  /// @return 復元処理完了を表す Future
  Future<void> _restore() async {
    final loc = AppLocalizations.of(context)!;
    final backupTime = _viewModel.backupTime;
    if (backupTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc.noBackupData)),
      );
      return;
    }
    final formatted = DateFormat('yyyy/MM/dd HH:mm').format(backupTime);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        content: Text(loc.restoreConfirm(formatted)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(loc.cancel)),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(loc.ok)),
        ],
      ),
    );
    if (confirm != true) return;
    final time = await _viewModel.restore();
    if (!mounted) return;
    if (time == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc.noBackupData)),
      );
      return;
    }
    final t = DateFormat('yyyy/MM/dd HH:mm').format(time);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(loc.restoreDoneWithTime(t))),
    );
  }

  /// @brief 設定画面のUIを構築する
  /// @param context ビルドコンテキスト
  /// @return 各種設定カード・スイッチ・バックアップ/復元ボタンを含む Scaffold ウィジェット
  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(loc.settings)),
      body: ListView(
        padding: const EdgeInsets.all(8),
        children: [
          // データ設定に関するカード
          // カテゴリ設定や品種設定へ遷移するカード
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.category),
                  title: Text(loc.categorySettings),
                  subtitle: Text(loc.categorySettingsDesc),
                  // カテゴリ設定画面へ遷移
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CategorySettingsPage(
                          initial: widget.categories,
                          onChanged: widget.onChanged,
                        ),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.label),
                  title: Text(loc.itemTypeSettings),
                  subtitle: Text(loc.itemTypeSettingsDesc),
                  // 品種設定画面へ遷移
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ItemTypeSettingsPage(categories: widget.categories),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          // 言語設定を行うカード
          Card(
            child: ListTile(
              leading: const Icon(Icons.language),
              title: Text(loc.language),
              subtitle: Text(loc.languageDesc),
              // 言語設定画面へ遷移
              onTap: () async {
                final locale = await Navigator.push<Locale>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => LanguageSettingsPage(
                      current: Localizations.localeOf(context),
                      onSelected: (l) => Navigator.pop(context, l),
                    ),
                  ),
                );
                if (locale != null) widget.onLocaleChanged(locale);
              },
            ),
          ),
          // 機能設定に関するカード
          // アプリの機能設定を行うカード
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.playlist_add_check),
                  title: Text(loc.buyListConditionSettings),
                  subtitle: Text(loc.buyListConditionSettingsDesc),
                  // 買い物予報条件設定画面へ遷移
                  onTap: () async {
                    final changed = await Navigator.push<bool>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const BuyListConditionSettingsPage(),
                      ),
                    );
                    if (changed == true) widget.onConditionChanged();
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.analytics),
                  title: Text(loc.purchaseDecisionSettings),
                  subtitle: Text(loc.purchaseDecisionSettingsDesc),
                  // 購入判定設定画面へ遷移
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const PurchaseDecisionSettingsPage(),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                // 広告表示の切り替えスイッチ
                SwitchListTile(
                  title: Text(loc.showAds),
                  subtitle: Text(loc.adsDesc),
                  value: _viewModel.adsEnabled,
                  onChanged: (v) => _viewModel.saveAds(v),
                  secondary: const Icon(Icons.ads_click),
                ),
              ],
            ),
          ),
          // バックアップ・復元に関するカード
          // バックアップと復元をまとめたカード
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // バックアップ実行ボタン
                  FilledButton.icon(
                    key: const Key('backupButton'),
                    onPressed: _backup,
                    icon: const Icon(Icons.backup),
                    label: Text(loc.backup),
                  ),
                  // バックアップ日時の表示
                  Padding(
                    padding: const EdgeInsets.only(top: 4, bottom: 12),
                    child: Text(
                      _viewModel.backupTime != null
                          ? DateFormat('yyyy/MM/dd HH:mm').format(_viewModel.backupTime!)
                          : loc.noBackupYet,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  // 復元実行ボタン
                  FilledButton.icon(
                    key: const Key('restoreButton'),
                    onPressed: _restore,
                    icon: const Icon(Icons.restore),
                    label: Text(loc.restore),
                  ),
                  // 復元日時の表示
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      _viewModel.restoredTime != null
                          ? DateFormat('yyyy/MM/dd HH:mm').format(_viewModel.restoredTime!)
                          : loc.noRestoreYet,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
