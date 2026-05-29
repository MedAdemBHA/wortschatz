import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final NotificationService instance = NotificationService._();
  NotificationService._();

  static const _nativeChannel = MethodChannel('wortschatz/notifications');
  static const _channelId = 'wortschatz_daily';
  static const _channelName = 'Daily Study Reminder';
  static const _channelDescription =
      'Reminds you to review your cards every day';

  static const _androidDetails = AndroidNotificationDetails(
    _channelId,
    _channelName,
    channelDescription: _channelDescription,
    importance: Importance.max,
    priority: Priority.high,
    icon: 'ic_notification',
    playSound: true,
    enableVibration: true,
  );

  static const _notificationDetails =
      NotificationDetails(android: _androidDetails);

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  bool _channelCreated = false;
  bool _tzReady = false;

  Future<void> init() async {
    if (_initialized) return;
    try {
      const android = AndroidInitializationSettings('ic_notification');
      await _plugin.initialize(
        const InitializationSettings(android: android),
      );
      _initialized = true;
    } catch (_) {
      _initialized = false;
      rethrow;
    }
    await _ensureChannel();
  }

  Future<void> _ensureChannel() async {
    if (_channelCreated) return;
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await android?.createNotificationChannel(
        const AndroidNotificationChannel(
          _channelId,
          _channelName,
          description: _channelDescription,
          importance: Importance.max,
          playSound: true,
          enableVibration: true,
        ),
      );
      _channelCreated = true;
    } catch (_) {
      // Channel creation is best-effort; the plugin will also auto-create it.
    }
  }

  Future<void> _ensureTimezone() async {
    if (_tzReady) return;
    try {
      tz.initializeTimeZones();
      final tzName = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(tzName));
      _tzReady = true;
    } catch (_) {
      // Fall back to UTC; scheduling will still work but may be offset.
      _tzReady = true;
    }
  }

  Future<bool> requestPermissions() async {
    try {
      await init();
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final result = await android?.requestNotificationsPermission();
      return result ?? true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> areNotificationsEnabled() async {
    try {
      await init();
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final result = await android?.areNotificationsEnabled();
      return result ?? true;
    } catch (_) {
      return true;
    }
  }

  Future<void> openNotificationSettings() async {
    try {
      await _nativeChannel.invokeMethod<void>('openNotificationSettings');
    } catch (_) {}
  }

  Future<bool> canScheduleExactAlarms() async {
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      return await android?.canScheduleExactNotifications() ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> requestExactAlarmPermission() async {
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      return await android?.requestExactAlarmsPermission() ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> ensureReadyForSettings() async {
    try {
      await init();
      return await requestPermissions();
    } catch (_) {
      return false;
    }
  }

  Future<void> showTestNotification() async {
    await init();
    await _plugin.show(
      1,
      'Wortschatz',
      'التنبيهات تخدم ✅',
      _notificationDetails,
    );
  }

  Future<void> scheduleDailyReminder(int hour, int minute) async {
    await init();
    await _ensureTimezone();
    await _resetReminderNotificationCache();

    final scheduled = _nextReminderTime(hour, minute);

    try {
      final mode = await canScheduleExactAlarms()
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle;
      await _schedule(scheduled, mode);
    } catch (_) {
      await _resetReminderNotificationCache();
      try {
        await _schedule(
            scheduled, AndroidScheduleMode.inexactAllowWhileIdle);
      } catch (_) {
        // Give up silently.
      }
    }
  }

  Future<void> scheduleDailyReminderSafely(int hour, int minute) async {
    try {
      await scheduleDailyReminder(hour, minute);
    } catch (_) {}
  }

  tz.TZDateTime _nextReminderTime(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  Future<void> _schedule(
    tz.TZDateTime scheduled,
    AndroidScheduleMode mode,
  ) {
    return _plugin.zonedSchedule(
      0,
      'Wortschatz',
      'وقت مراجعة بطاقاتك',
      scheduled,
      _notificationDetails,
      androidScheduleMode: mode,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  static const _backupId = 2;

  /// Weekly reminder to export a data backup. Defaults to Sunday evening.
  Future<void> scheduleWeeklyBackupReminder(
    String title,
    String body, {
    int weekday = DateTime.sunday,
    int hour = 19,
    int minute = 0,
  }) async {
    await init();
    await _ensureTimezone();
    try {
      await _plugin.cancel(_backupId);
    } catch (_) {}

    final scheduled = _nextWeekly(weekday, hour, minute);
    try {
      final mode = await canScheduleExactAlarms()
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle;
      await _scheduleWeekly(scheduled, title, body, mode);
    } catch (_) {
      try {
        await _scheduleWeekly(
            scheduled, title, body, AndroidScheduleMode.inexactAllowWhileIdle);
      } catch (_) {
        // Give up silently.
      }
    }
  }

  Future<void> cancelBackupReminder() async {
    try {
      await init();
    } catch (_) {}
    try {
      await _plugin.cancel(_backupId);
    } catch (_) {}
  }

  tz.TZDateTime _nextWeekly(int weekday, int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    while (scheduled.weekday != weekday || !scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  Future<void> _scheduleWeekly(
    tz.TZDateTime scheduled,
    String title,
    String body,
    AndroidScheduleMode mode,
  ) {
    return _plugin.zonedSchedule(
      _backupId,
      title,
      body,
      scheduled,
      _notificationDetails,
      androidScheduleMode: mode,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
    );
  }

  Future<void> cancelAll() async {
    try {
      await init();
    } catch (_) {}
    await _resetReminderNotificationCache();
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }

  Future<void> _resetReminderNotificationCache() async {
    try {
      await _nativeChannel.invokeMethod<void>('resetReminderNotificationCache');
    } catch (_) {
      try {
        await _plugin.cancel(0);
      } catch (_) {}
    }
  }
}
