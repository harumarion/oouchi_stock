import 'package:flutter/material.dart';
import 'package:oouchi_stock/presentation/pages/buy_list_page.dart';
import 'package:oouchi_stock/presentation/pages/inventory_page.dart';
import 'package:oouchi_stock/presentation/pages/home_page.dart';
import 'package:oouchi_stock/presentation/pages/price_list_page.dart'; // セール情報管理画面
import 'package:oouchi_stock/i18n/app_localizations.dart';
import 'package:oouchi_stock/presentation/widgets/ad_banner.dart';

/// @brief アプリのメイン画面（RootNavigationPage）
///
/// 画面名: ルートナビゲーション画面
/// 下部のナビゲーションバーで「買い物リスト」「在庫一覧」「買い物予報」「セール情報管理」を切り替え、常時下部バナー広告を表示する
class RootNavigationPage extends StatefulWidget {
  /// @brief RootNavigationPage のコンストラクタ
  /// @param key ウィジェットキー
  const RootNavigationPage({super.key});

  /// @brief ルートナビゲーション画面の状態管理クラスを生成する
  /// @return 生成された _RootNavigationPageState インスタンス
  @override
  State<RootNavigationPage> createState() => _RootNavigationPageState();
}

/// @brief RootNavigationPage の状態管理クラス
///
/// 選択中タブインデックス・遅延生成フラグ・各タブ画面のインスタンスおよび再表示時の更新を制御する
class _RootNavigationPageState extends State<RootNavigationPage> {
  /// _index: 現在選択中のボトムナビゲーションメニューインデックス
  int _index = 0;

  /// _buyListKey: 買い物リスト画面（BuyListPage）の状態へアクセスするためのキー
  final GlobalKey<BuyListPageState> _buyListKey = GlobalKey();

  /// _inventoryKey: 在庫一覧画面（InventoryPage）の状態へアクセスするためのキー
  final GlobalKey<InventoryPageState> _inventoryKey = GlobalKey();

  /// _activatedTabs: 一度でも表示されたタブを管理し、未表示タブの不要な初期ロードとストリーム監視を防ぐフラグ配列
  late final List<bool> _activatedTabs = [true, false, false, false];

  /// _pages: 各ナビゲーションインデックスに対応する画面ウィジェットリスト（0: 買い物リスト, 1: 在庫一覧, 2: 買い物予報, 3: セール情報管理）
  late final List<Widget> _pages = [
    // 非 const コンストラクタのため const を付けない
    BuyListPage(key: _buyListKey),
    InventoryPage(key: _inventoryKey),
    const HomePage(),
    const PriceListPage(),
  ];

  /// @brief ルートナビゲーション画面のUIを構築する
  /// @param context ビルドコンテキスト
  /// @return IndexedStack・広告バナー・BottomNavigationBar を含む Scaffold ウィジェット
  @override
  Widget build(BuildContext context) {
    // 画面をインデックスで切り替える（未訪問のタブは空のプレースホルダーにして遅延生成）
    return Scaffold(
      body: Column(
        children: [
          // 各画面を表示する領域
          Expanded(
            child: IndexedStack(
              index: _index,
              children: List<Widget>.generate(
                _pages.length,
                (i) => _activatedTabs[i] ? _pages[i] : const SizedBox.shrink(),
              ),
            ),
          ),
          // 画面下部に常に表示する広告バナー
          const AdBanner(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _index,
        onTap: (i) {
          final wasActivated = _activatedTabs[i];
          setState(() {
            _activatedTabs[i] = true;
            _index = i;
          });
          // すでに初期化済みのタブへ切り替えたときのみ最新状態へ更新
          if (wasActivated) {
            if (i == 0) {
              _buyListKey.currentState?.refresh();
            } else if (i == 1) {
              _inventoryKey.currentState?.refresh();
            }
          }
        },
        items: [
          // 買い物リスト
          BottomNavigationBarItem(
            // アイコンサイズを大きめに設定
            icon: const Icon(Icons.list_alt, size: 36),
            label: AppLocalizations.of(context)!.buyList,
          ),
          // 在庫一覧
          BottomNavigationBarItem(
            icon: const Icon(Icons.inventory_2, size: 36),
            label: AppLocalizations.of(context)!.inventoryList,
          ),
          // 買い物予報
          BottomNavigationBarItem(
            icon: const Icon(Icons.event_note, size: 36),
            label: AppLocalizations.of(context)!.buyListTitle,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.price_change, size: 36),
            label: AppLocalizations.of(context)!.saleInfo,
          ),
        ],
      ),
    );
  }
}
