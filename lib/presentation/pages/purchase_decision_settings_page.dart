import 'package:flutter/material.dart';
import 'package:oouchi_stock/i18n/app_localizations.dart';
import 'package:oouchi_stock/core/di/dependency_factory.dart';
import 'package:oouchi_stock/domain/entities/purchase_decision_settings.dart';
import 'package:oouchi_stock/presentation/widgets/number_text_form_field.dart';

/// @brief 購入判定設定画面（PurchaseDecisionSettingsPage）
///
/// 画面名: 購入判定設定画面
/// 設定画面のメニュー「購入判定設定」タップ時に表示され、
/// 慎重判定日数・買い時判定日数・値引き率しきい値を入力して保存する
class PurchaseDecisionSettingsPage extends StatefulWidget {
  /// @brief PurchaseDecisionSettingsPage のコンストラクタ
  /// @param key ウィジェットキー
  const PurchaseDecisionSettingsPage({super.key});

  /// @brief 購入判定設定画面の状態管理クラスを生成する
  /// @return 生成された _PurchaseDecisionSettingsPageState インスタンス
  @override
  State<PurchaseDecisionSettingsPage> createState() =>
      _PurchaseDecisionSettingsPageState();
}

/// @brief PurchaseDecisionSettingsPage の状態管理クラス
///
/// 保存済みの購入判定設定読み込み・入力値保持・保存ボタン押下処理を制御する
class _PurchaseDecisionSettingsPageState
    extends State<PurchaseDecisionSettingsPage> {
  /// _cautious: 慎重判定日数の入力値
  int _cautious = 3;

  /// _best: 買い時判定日数の入力値
  int _best = 3;

  /// _percent: 値引き率しきい値の入力値（%）
  double _percent = 10;

  /// @brief 画面初期化時に保存済みの購入判定設定を読み込む
  @override
  void initState() {
    super.initState();
    // 初期表示時に保存済み設定を読み込む
    _load();
  }

  /// @brief 保存済みの購入判定設定を読み込み画面状態へ反映する
  /// @return 読込完了を表す Future
  Future<void> _load() async {
    // 保存済み設定の読み込み
    final s = await DependencyFactory.instance.loadPurchaseDecisionSettings();
    if (!mounted) return;
    setState(() {
      _cautious = s.cautiousDays;
      _best = s.bestTimeDays;
      _percent = s.discountPercent;
    });
  }

  /// @brief 保存ボタン押下時に現在の入力値を購入判定設定として保存する
  /// @return 保存完了を表す Future
  Future<void> _save() async {
    // 保存ボタン押下時に現在の入力値を設定として保持
    await DependencyFactory.instance.savePurchaseDecisionSettings(
      PurchaseDecisionSettings(
        cautiousDays: _cautious,
        bestTimeDays: _best,
        discountPercent: _percent,
      ),
    );
  }

  /// @brief 画面破棄時のクリーンアップ処理を行う
  @override
  void dispose() {
    super.dispose();
  }

  /// @brief 購入判定設定画面のUIを構築する
  /// @param context ビルドコンテキスト
  /// @return 数値入力欄と保存ボタンを含む Scaffold ウィジェット
  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    // 画面を構築。各数値を入力して保存ボタンで設定を反映し、
    // Navigator.pop で前の画面に戻る
    return Scaffold(
      appBar: AppBar(title: Text(loc.purchaseDecisionSettings)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          NumberTextFormField(
            label: loc.cautiousDaysLabel,
            initial: _cautious.toString(),
            onChanged: (v) => _cautious = int.tryParse(v) ?? _cautious,
          ),
          NumberTextFormField(
            label: loc.bestDaysLabel,
            initial: _best.toString(),
            onChanged: (v) => _best = int.tryParse(v) ?? _best,
          ),
          NumberTextFormField(
            label: loc.discountPercentLabel,
            initial: _percent.toString(),
            onChanged: (v) => _percent = double.tryParse(v) ?? _percent,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () async {
              await _save();
              if (mounted) Navigator.pop(context, true);
            },
            // 設定を保存して前の画面に戻る
            child: Text(loc.save),
          ),
        ],
      ),
    );
  }
}
