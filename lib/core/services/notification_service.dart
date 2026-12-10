import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// @brief ローカル通知を管理するサービスクラス
///
/// 通知プラグインの初期化および週次の定時ローカル通知スケジューリングを提供する
class NotificationService {
  /// _plugin: ローカル通知を扱うプラグインインスタンス
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  /// @brief 通知プラグインとタイムゾーン情報を初期化する（アプリ起動時に呼び出される）
  /// @return 初期化完了を表す Future
  Future<void> init() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    const settings = InitializationSettings(android: android, iOS: ios);
    await _plugin.initialize(settings);
    tz.initializeTimeZones();
  }

  /// @brief 指定した曜日・時刻に該当する次回の通知日時を計算する
  /// @param weekday 通知する曜日（DateTime.monday ～ DateTime.sunday）
  /// @param hour 通知する時（0～23）
  /// @param minute 通知する分（0～59）
  /// @return 現在時刻以降の次回通知予定日時（TZDateTime）
  tz.TZDateTime _nextInstance(int weekday, int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    while (scheduled.weekday != weekday || scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  /// @brief 毎週指定した曜日・時刻にローカル通知をスケジュール登録する
  /// @param id 通知を識別する一意のID
  /// @param title 通知のタイトル文字列
  /// @param body 通知の本文文字列
  /// @param weekday 通知する曜日（デフォルトは金曜日）
  /// @param hour 通知する時（デフォルトは18時）
  /// @param minute 通知する分（デフォルトは0分）
  /// @return スケジュール登録完了を表す Future
  Future<void> scheduleWeekly({
    required int id,
    required String title,
    required String body,
    int weekday = DateTime.friday,
    int hour = 18,
    int minute = 0,
  }) async {
    await _plugin.zonedSchedule(
      id,
      title,
      body,
      _nextInstance(weekday, hour, minute),
      const NotificationDetails(
        android: AndroidNotificationDetails('buy_list', 'Buy List'),
      ),
      androidAllowWhileIdle: true,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
    );
  }
}
