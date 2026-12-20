/// @brief BuyItemReason: 買い物リストへの追加理由を表す列挙型
///
/// 手動追加や各種画面からの追加、自動追加の種別を識別するために使用する。
enum BuyItemReason {
  /// 手動追加
  manual,
  /// 在庫画面から追加
  inventory,
  /// セール管理から追加
  sale,
  /// 予報画面から追加
  prediction,
  /// 在庫ゼロによる自動追加
  autoEmergency,
  /// 買い時判定による自動追加
  autoBestTime,
  /// 残り日数不足による自動追加
  autoCautious,
  /// まとめ買い推奨による自動追加
  autoBulk,
}

/// @brief BuyItem: 買い物リストの1項目を表すエンティティ
///
/// 商品名・カテゴリ・紐づく在庫ID（[inventoryId]）・追加理由を保持し、
/// 買い物リストおよび買い物予報リストの項目として利用される。
class BuyItem {
  /// name: 商品名
  final String name;

  /// category: カテゴリ名
  final String category;

  /// inventoryId: 紐づく在庫ID（任意）
  final String? inventoryId;

  /// reason: 追加理由
  final BuyItemReason reason;

  /// @brief BuyItem インスタンスを生成する
  /// @param name 商品名
  /// @param category カテゴリ名
  /// @param inventoryId 紐づく在庫ID（任意）
  /// @param reason 追加理由（デフォルトは manual）
  const BuyItem(
    this.name,
    this.category, [
    this.inventoryId,
    this.reason = BuyItemReason.manual,
  ]);

  /// @brief 永続化用のキー文字列を取得する
  /// @return カテゴリー名|商品名|在庫ID|理由 の形式のキー文字列
  String get key => '$category|$name|${inventoryId ?? ''}|${reason.name}';

  /// @brief 保存されたキー文字列から BuyItem を復元する
  /// @param key 永続化されていたキー文字列
  /// @return 復元された BuyItem インスタンス
  static BuyItem fromKey(String key) {
    final parts = key.split('|');
    BuyItemReason r = BuyItemReason.manual;
    if (parts.length >= 4) {
      r = BuyItemReason.values
          .firstWhere((e) => e.name == parts[3], orElse: () => BuyItemReason.manual);
    }
    if (parts.length >= 3) {
      return BuyItem(
        parts[1],
        parts[0],
        parts[2].isEmpty ? null : parts[2],
        r,
      );
    } else if (parts.length == 2) {
      return BuyItem(parts[1], parts[0], null, r);
    }
    return BuyItem(key, '', null, r);
  }
}
