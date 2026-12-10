import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:oouchi_stock/core/utils/firestore_refs.dart';
import 'package:oouchi_stock/domain/usecases/load_ad_enabled.dart';
import 'package:oouchi_stock/domain/usecases/save_ad_enabled.dart';
import 'package:oouchi_stock/core/di/dependency_factory.dart';

/// @brief 設定画面（SettingsPage）の状態を管理する ViewModel
///
/// 広告表示設定の読み書き、および Firestore データのローカルバックアップ・復元を担当する。
class SettingsViewModel extends ChangeNotifier {
  /// backupTime: 最後にバックアップを実行した日時
  DateTime? backupTime;

  /// restoredTime: 最後にバックアップから復元した日時
  DateTime? restoredTime;

  /// adsEnabled: 広告表示が有効かどうか
  bool adsEnabled = true;

  /// _loadAdEnabled: 広告表示設定読み込みユースケース
  final LoadAdEnabled _loadAdEnabled;

  /// _saveAdEnabled: 広告表示設定保存ユースケース
  final SaveAdEnabled _saveAdEnabled;

  /// @brief 設定画面用の ViewModel を生成し、バックアップ・復元日時と広告設定を読み込む
  /// @param factory テスト時などに差し替え可能な DI ファクトリ
  SettingsViewModel({DependencyFactory? factory})
      : _loadAdEnabled =
            (factory ?? DependencyFactory.instance).createLoadAdEnabled(),
        _saveAdEnabled =
            (factory ?? DependencyFactory.instance).createSaveAdEnabled() {
    loadTimes();
    loadAds();
  }

  /// @brief 現在の Firebase ユーザー ID を安全に取得する（Firebase 未初期化時は null）
  /// @return ユーザー ID（未ログインまたは未初期化時は null）
  String? get _safeUid {
    try {
      return FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      return null;
    }
  }

  /// @brief SharedPreferences から最終バックアップ日時および最終復元日時を読み込む
  /// @return 非同期処理の完了を表す Future
  Future<void> loadTimes() async {
    try {
      final uid = _safeUid;
      if (uid == null) return;
      final prefs = await SharedPreferences.getInstance();
      final backupStr = prefs.getString('backup_time_$uid');
      final restoreStr = prefs.getString('restore_time_$uid');
      backupTime = backupStr != null ? DateTime.tryParse(backupStr) : null;
      restoredTime = restoreStr != null ? DateTime.tryParse(restoreStr) : null;
      notifyListeners();
    } catch (e, s) {
      debugPrint('SettingsViewModel.loadTimes failed: $e\n$s');
    }
  }

  /// @brief 広告表示設定を読み込み、画面へ通知する
  /// @return 非同期処理の完了を表す Future
  Future<void> loadAds() async {
    adsEnabled = await _loadAdEnabled();
    notifyListeners();
  }

  /// @brief 設定画面で広告表示スイッチを切り替えた際に設定を保存して画面へ通知する
  /// @param value 広告表示を有効にする場合 true
  /// @return 非同期処理の完了を表す Future
  Future<void> saveAds(bool value) async {
    await _saveAdEnabled(value);
    adsEnabled = value;
    notifyListeners();
  }

  /// @brief 設定画面でバックアップ実行時にカテゴリ・在庫データを端末へ JSON 保存する
  /// @return 非同期処理の完了を表す Future（未ログイン時は処理中断）
  Future<void> backup() async {
    final uid = _safeUid;
    if (uid == null) return;
    final prefs = await SharedPreferences.getInstance();
    final catSnap = await userCollection('categories').get();
    final invSnap = await userCollection('inventory').get();
    final data = {
      'categories': catSnap.docs.map((d) {
        final m = d.data();
        final ts = m['createdAt'];
        if (ts is Timestamp) m['createdAt'] = ts.toDate().toIso8601String();
        return m;
      }).toList(),
      'inventory': invSnap.docs.map((d) {
        final m = d.data();
        final ts = m['createdAt'];
        if (ts is Timestamp) m['createdAt'] = ts.toDate().toIso8601String();
        return m;
      }).toList(),
    };
    final now = DateTime.now();
    await prefs.setString('backup_$uid', jsonEncode(data));
    await prefs.setString('backup_time_$uid', now.toIso8601String());
    backupTime = now;
    notifyListeners();
  }

  /// @brief 設定画面で復元実行時にローカルのバックアップデータから Firestore データを復元する
  /// @return 復元元のバックアップ日時（未ログインまたはバックアップ不在時は null）
  Future<DateTime?> restore() async {
    final uid = _safeUid;
    if (uid == null) return null;
    final prefs = await SharedPreferences.getInstance();
    final text = prefs.getString('backup_$uid');
    final timeStr = prefs.getString('backup_time_$uid');
    if (text == null || timeStr == null) {
      return null;
    }
    final backupTime = DateTime.parse(timeStr);
    final data = jsonDecode(text);
    final batch = FirebaseFirestore.instance.batch();
    final catRef = userCollection('categories');
    final invRef = userCollection('inventory');
    final catDocs = await catRef.get();
    for (final d in catDocs.docs) {
      batch.delete(d.reference);
    }
    final invDocs = await invRef.get();
    for (final d in invDocs.docs) {
      batch.delete(d.reference);
    }
    for (final c in (data['categories'] as List)) {
      batch.set(catRef.doc(), Map<String, dynamic>.from(c));
    }
    for (final i in (data['inventory'] as List)) {
      batch.set(invRef.doc(), Map<String, dynamic>.from(i));
    }
    await batch.commit();
    await prefs.setString('restore_time_$uid', backupTime.toIso8601String());
    restoredTime = backupTime;
    notifyListeners();
    return backupTime;
  }
}
