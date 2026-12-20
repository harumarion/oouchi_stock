import 'package:flutter/material.dart';
import 'package:oouchi_stock/i18n/app_localizations.dart';
import 'package:oouchi_stock/core/di/dependency_factory.dart';
import 'package:oouchi_stock/domain/entities/buy_list_condition_settings.dart';
import 'package:oouchi_stock/presentation/widgets/number_text_form_field.dart';

/// @brief 買い物予報条件設定画面（BuyListConditionSettingsPage）
///
/// 画面名: 買い物予報条件設定画面
/// 設定画面から遷移し、買い物予報の判定に使用する条件種別・しきい値・残り日数を入力して保存する
class BuyListConditionSettingsPage extends StatefulWidget {
  /// @brief BuyListConditionSettingsPage のコンストラクタ
  /// @param key ウィジェットキー
  const BuyListConditionSettingsPage({super.key});

  /// @brief 買い物予報条件設定画面の状態管理クラスを生成する
  /// @return 生成された _BuyListConditionSettingsPageState インスタンス
  @override
  State<BuyListConditionSettingsPage> createState() => _BuyListConditionSettingsPageState();
}

/// @brief BuyListConditionSettingsPage の状態管理クラス
///
/// 保存済み条件の読み込み、ラジオボタン・数値入力の編集、保存ボタン押下イベントを管理する
class _BuyListConditionSettingsPageState
    extends State<BuyListConditionSettingsPage> {
  /// _type: 現在選択されている買い物予報条件種別
  BuyListConditionType _type = BuyListConditionType.threshold;

  /// _threshold: 在庫容量しきい値の入力値
  double _threshold = 0;

  /// _days: 残り日数条件の入力値
  int _days = 7;

  /// @brief 画面初期化時に保存済みの買い物予報条件を読み込む
  @override
  void initState() {
    super.initState();
    _load();
  }

  /// @brief 永続化された買い物予報条件設定を読み込み画面状態へ反映する
  /// @return 読込完了を表す Future
  Future<void> _load() async {
    // 保存済みの条件を取得
    final settings =
        await DependencyFactory.instance.loadBuyListConditionSettings();
    if (!mounted) return;
    setState(() {
      _type = settings.type;
      _threshold = settings.threshold;
      _days = settings.days;
    });
  }

  /// @brief 保存ボタン押下時に現在の買い物予報条件を永続化する
  /// @return 保存完了を表す Future
  Future<void> _save() async {
    await DependencyFactory.instance.saveBuyListConditionSettings(
      BuyListConditionSettings(type: _type, threshold: _threshold, days: _days),
    );
  }

  /// @brief 画面破棄時のクリーンアップ処理を行う
  @override
  void dispose() {
    super.dispose();
  }

  /// @brief 買い物予報条件設定画面のUIを構築する
  /// @param context ビルドコンテキスト
  /// @return 条件選択ラジオボタン・数値入力欄・保存ボタンを含む Scaffold ウィジェット
  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    // 画面描画。しきい値や日数を入力し、保存ボタンで設定を更新する
    return Scaffold(
      appBar: AppBar(title: Text(loc.buyListConditionSettings)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          RadioListTile<BuyListConditionType>(
            value: BuyListConditionType.threshold,
            groupValue: _type,
            title: Text(loc.thresholdCondition),
            onChanged: (v) => setState(() => _type = v!),
          ),
          NumberTextFormField(
            label: loc.thresholdLabel,
            initial: _threshold.toString(),
            onChanged: (v) => _threshold = double.tryParse(v) ?? _threshold,
          ),
          RadioListTile<BuyListConditionType>(
            value: BuyListConditionType.days,
            groupValue: _type,
            title: Text(loc.daysCondition),
            onChanged: (v) => setState(() => _type = v!),
          ),
          NumberTextFormField(
            label: loc.daysLabel,
            initial: _days.toString(),
            onChanged: (v) => _days = int.tryParse(v) ?? _days,
          ),
          RadioListTile<BuyListConditionType>(
            value: BuyListConditionType.or,
            groupValue: _type,
            title: Text(loc.orCondition),
            onChanged: (v) => setState(() => _type = v!),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            // 保存ボタンが押されたときの処理
            onPressed: () async {
              await _save();
              if (mounted) Navigator.pop(context, true);
            },
            child: Text(loc.save),
          ),
        ],
      ),
    );
  }
}
