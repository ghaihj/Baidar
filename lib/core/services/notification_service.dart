import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';
import 'dart:typed_data';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  /// ✅ التهيئة
  Future<void> init() async {
    // 1) تهيئة الـ timezone
    tz.initializeTimeZones();
    await _setLocalTimeZone();

    // 2) إعدادات Android
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');

    // 3) إعدادات iOS
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    // 4) التهيئة
    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // 5) طلب الإذن
    await _requestPermissions();
  }

  /// ✅ تحديد المنطقة الزمنية
  Future<void> _setLocalTimeZone() async {
    try {
      final timeZoneName = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timeZoneName));
    } catch (e) {
      print('⚠️ Timezone error: $e');
      tz.setLocalLocation(tz.getLocation('UTC'));
    }
  }

  /// ✅ طلب الإذن
  Future<void> _requestPermissions() async {
    await _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (androidPlugin != null) {
      await androidPlugin.requestNotificationsPermission(); // ← ✅ رجعناه
      await androidPlugin.requestExactAlarmsPermission(); // ← ✅ رجعناه
    }
  }

  // جدولة إشعار
  Future<void> scheduleReminder({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    required ReminderType type,
  }) async {
    final tzDate = _convertToTZDateTime(scheduledDate);

    final androidDetails = AndroidNotificationDetails(
      'plant_reminders_v2',
      'تذكيرات النباتات',
      channelDescription: 'تنبيهات مواعيد ري وتسميد النباتات',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      vibrationPattern: Int64List.fromList([0, 1000, 500, 1000]),
      styleInformation: BigTextStyleInformation(body),
      icon: '@mipmap/ic_launcher',
      color: type == ReminderType.watering
          ? const Color(0xFF2196F3)
          : const Color(0xFFFF9800),
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    // ✅ شلينا localizations (مو parameter موجود)
    await _plugin.zonedSchedule(
      id,
      title,
      body,
      tzDate,
      details,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      androidAllowWhileIdle: true,
    );

    print('✅ Notification scheduled for: $scheduledDate (ID: $id)');
  }

  /// ✅ تحويل DateTime
  tz.TZDateTime _convertToTZDateTime(DateTime date) {
    return tz.TZDateTime.from(date, tz.local);
  }

  /// ✅ إلغاء إشعار
  Future<void> cancelReminder(int id) async {
    await _plugin.cancel(id);
    print('✅ Notification canceled (ID: $id)');
  }

  /// ✅ إلغاء الكل
  Future<void> cancelAll() async {
    await _plugin.cancelAll();
    print('✅ All notifications canceled');
  }

  void _onNotificationTapped(NotificationResponse response) {
    print('🔔 Notification tapped: ${response.payload}');
  }
}

enum ReminderType { watering, fertilizing }
