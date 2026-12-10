import 'package:flutter/material.dart';
import 'package:oouchi_stock/i18n/app_localizations.dart';
import 'package:oouchi_stock/presentation/viewmodels/sale_list_viewmodel.dart';
import 'package:oouchi_stock/core/utils/localization_extensions.dart';
import 'package:oouchi_stock/presentation/widgets/sale_item_card.dart';

/// @brief 買い得リスト画面（SaleListPage）
///
/// 画面名: 買い得リスト画面
/// セール対象商品の検索・通知トグル・並び替えメニューおよび買い物リスト追加カード一覧を提供する
class SaleListPage extends StatefulWidget {
  /// @brief SaleListPage のコンストラクタ
  /// @param key ウィジェットキー
  const SaleListPage({super.key});

  /// @brief 買い得リスト画面の状態管理クラスを生成する
  /// @return 生成された _SaleListPageState インスタンス
  @override
  State<SaleListPage> createState() => _SaleListPageState();
}

/// @brief SaleListPage の状態管理クラス
///
/// 買い得リスト用 ViewModel の保持・通知設定やソート変更に応じた画面再描画を制御する
class _SaleListPageState extends State<SaleListPage> {
  /// _viewModel: 買い得リストの検索・並び替え・通知設定・追加処理を管理する ViewModel
  late final SaleListViewModel _viewModel;

  /// @brief 画面初期化時に ViewModel を生成し変更リスナーを登録する
  @override
  void initState() {
    super.initState();
    _viewModel = SaleListViewModel()..addListener(() { if (mounted) setState(() {}); });
  }

  /// @brief 買い得リスト画面のUIを構築する
  /// @param context ビルドコンテキスト
  /// @return 通知/ソートボタン・検索バー・セールカード一覧を含む Scaffold ウィジェット
  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final sorted = _viewModel.filteredItems;
    return Scaffold(
      appBar: AppBar(
        title: Text(loc.saleListTitle()),
        actions: [
          // 通知アイコンのトグルボタン。タップでオン/オフを切り替える
          IconButton(
            tooltip: loc.saleNotify(),
            isSelected: _viewModel.notify,
            selectedIcon: const Icon(Icons.notifications),
            icon: const Icon(Icons.notifications_none),
            onPressed: () =>
                _viewModel.updateNotify(!_viewModel.notify),
          ),
          // 並び替えメニューを開くポップアップボタン
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort),
            onSelected: _viewModel.updateSort,
            itemBuilder: (context) => [
              PopupMenuItem(value: 'end', child: Text(loc.sortEndDate())),
              PopupMenuItem(value: 'discount', child: Text(loc.sortDiscount())),
              PopupMenuItem(value: 'unit', child: Text(loc.sortUnitPrice)),
              PopupMenuItem(value: 'recommend', child: Text(loc.sortRecommend())),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            // セール一覧検索用 SearchBar
            child: SearchBar(
              controller: _viewModel.controller,
              hintText: loc.searchHint,
              leading: const Icon(Icons.search),
              onChanged: _viewModel.setSearch,
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: sorted.length,
              itemBuilder: (context, index) {
                final item = sorted[index];
                return SaleItemCard(
                  item: item,
                  // カードの「買い物リストに追加」ボタン押下時の処理を指定
                  onAdd: _viewModel.addToBuyList,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
