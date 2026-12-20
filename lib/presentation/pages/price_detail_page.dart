import 'package:flutter/material.dart';
import 'package:oouchi_stock/i18n/app_localizations.dart';
import 'package:oouchi_stock/presentation/viewmodels/price_detail_viewmodel.dart';
import "package:oouchi_stock/domain/entities/price_info.dart";
import 'package:oouchi_stock/core/utils/unit_localization.dart';
import 'package:oouchi_stock/presentation/pages/edit_price_page.dart';

/// @brief セール詳細情報表示画面（PriceDetailPage）
///
/// 画面名: セール詳細情報画面
/// 価格情報（カテゴリ・品種・商品名・確認日・期限・数量・総容量・価格・単価・店舗・URL・メモ）を表示し、編集画面への遷移ボタンを提供する
class PriceDetailPage extends StatefulWidget {
  /// info: 初期表示するセール情報エンティティ
  final PriceInfo info;

  /// @brief PriceDetailPage のコンストラクタ
  /// @param key ウィジェットキー
  /// @param info 初期表示する価格情報
  const PriceDetailPage({super.key, required this.info});

  /// @brief セール詳細情報表示画面の状態管理クラスを生成する
  /// @return 生成された _PriceDetailPageState インスタンス
  @override
  State<PriceDetailPage> createState() => _PriceDetailPageState();
}

/// @brief PriceDetailPage の状態管理クラス
///
/// 表示用 ViewModel の管理および編集ボタン押下時の編集画面遷移と更新反映を制御する
class _PriceDetailPageState extends State<PriceDetailPage> {
  /// viewModel: 画面状態を保持する ViewModel
  late final PriceDetailViewModel viewModel;

  /// @brief 画面初期化時に ViewModel を生成して変更リスナーを登録する
  @override
  void initState() {
    super.initState();
    viewModel = PriceDetailViewModel(widget.info)
      ..addListener(() { if (mounted) setState(() {}); });
  }

  /// @brief 画面破棄時に ViewModel のリソースを解放する
  @override
  void dispose() {
    viewModel.dispose();
    super.dispose();
  }

  /// @brief 編集アイコン押下時に編集画面を開き、戻ってきたら表示情報を更新する
  /// @return 編集および更新反映の完了を表す Future
  Future<void> _editPrice() async {
    final updated = await Navigator.push<PriceInfo>(
      context,
      MaterialPageRoute(builder: (_) => EditPricePage(info: viewModel.info)),
    );
    if (updated != null) {
      viewModel.updateInfo(updated);
    }
  }

  /// @brief セール詳細情報表示画面のUIを構築する
  /// @param context ビルドコンテキスト
  /// @return 編集ボタンと詳細タイル一覧を含む Scaffold ウィジェット
  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final info = viewModel.info;
    // 詳細画面用の標準テキストスタイル
    final textStyle = Theme.of(context).textTheme.bodyLarge;
    return Scaffold(
      appBar: AppBar(
        title: Text(info.itemName.isNotEmpty ? info.itemName : info.itemType),
        actions: [
          // セール情報編集ボタン
          IconButton(
            icon: const Icon(Icons.edit),
            // 編集アイコンタップで編集画面へ遷移
            onPressed: _editPrice,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildTile(context, loc.category, info.category),
          _buildTile(context, loc.itemType, info.itemType),
          _buildTile(context, loc.itemName, info.itemName),
          _buildTile(context, loc.checkedDate(_formatDate(info.checkedAt)), ''),
          _buildTile(context, loc.expiry(_formatDate(info.expiry)), ''),
          // 数量は単位を付けずに表示
          _buildTile(
            context,
            loc.count,
            info.count.toString(),
          ),
          // 総容量は単位付きで表示
          _buildTile(context, loc.totalVolumeLabel,
              '${info.totalVolume.toString()}${localizeUnit(context, info.unit)}'),
          _buildTile(context, loc.regularPrice, info.regularPrice.toString()),
          _buildTile(context, loc.salePrice, info.salePrice.toString()),
          _buildTile(context, loc.unitPriceLabel, info.unitPrice.toStringAsFixed(2)),
          _buildTile(context, loc.shop, info.shop),
          if (info.approvalUrl.isNotEmpty)
            _buildTile(context, loc.approvalUrl, info.approvalUrl, textStyle),
          if (info.memo.isNotEmpty) _buildTile(context, loc.memo, info.memo, textStyle),
        ],
      ),
    );
  }

  /// @brief 日付を表示用文字列（yyyy/M/d）にフォーマットする
  /// @param d フォーマット対象の日時
  /// @return 年/月/日形式の文字列
  String _formatDate(DateTime d) => '${d.year}/${d.month}/${d.day}';

  /// @brief ラベルと値を ListTile 形式で表示する共通ウィジェットを構築する
  /// @param context テーマ取得に利用する BuildContext
  /// @param label 左側に表示するラベル
  /// @param value 右側に表示する値
  /// @param style 任意で指定するテキストスタイル
  /// @return 項目表示用の ListTile ウィジェット
  Widget _buildTile(
      BuildContext context, String label, String value,
      [TextStyle? style]) {
    return ListTile(
      title: Text(label, style: Theme.of(context).textTheme.bodyLarge),
      trailing:
          Text(value, style: style ?? Theme.of(context).textTheme.bodyLarge),
    );
  }
}
