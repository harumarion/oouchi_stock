// 品種デフォルト値などの共通定数を利用
import 'package:oouchi_stock/core/utils/constants.dart';

/// @brief カテゴリごとの初期品種一覧定義
///
/// defaultItemTypes: カテゴリ名をキー、初期登録する品種名リストを値として保持するマップ
const Map<String, List<String>> defaultItemTypes = {
  '冷蔵庫': [itemTypeOther],
  '冷凍庫': [itemTypeOther],
  '日用品': [
    '柔軟剤',
    '洗濯洗剤',
    '食洗器洗剤',
    '衣料用漂白剤',
    'シャンプー',
    'コンディショナー',
    'オシャレ洗剤',
    'トイレ洗剤',
    '台所洗剤',
    '台所洗剤スプレー',
    '台所漂白',
    '台所漂白スプレー',
    'トイレ洗剤ふき',
    '台所清掃スプレー',
    'ハンドソープ',
  ],
};
