import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'dart:developer';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'dart:io';

import 'package:flutter_timezone/flutter_timezone.dart' as ft;

class NotificationService {
  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    // 1. Initialize Timezones
    tz.initializeTimeZones();
    try {
      final dynamic rawTimeZone = await ft.FlutterTimezone.getLocalTimezone();
      final String timeZoneName = rawTimeZone.toString();
      log('Raw Local Timezone: $timeZoneName');

      String locationName = timeZoneName;
      // Handle verbose "TimezoneInfo(ID, ...)" string
      if (timeZoneName.startsWith('TimezoneInfo(')) {
        final RegExp regex = RegExp(r'TimezoneInfo\(([^,]+),');
        final Match? match = regex.firstMatch(timeZoneName);
        if (match != null && match.groupCount >= 1) {
          locationName = match.group(1)!;
        }
      }

      tz.setLocalLocation(tz.getLocation(locationName));
    } catch (e) {
      log('Could not get local timezone: $e. Falling back to UTC.');
      try {
        tz.setLocalLocation(tz.getLocation('UTC'));
      } catch (e2) {
        log('Could not even set UTC: $e2');
      }
    }

    // 2. Android Initialization Settings
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('ic_notification');

    // 3. iOS/Linux (Generic) Initialization Settings
    final DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        );

    final InitializationSettings initializationSettings =
        InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: initializationSettingsDarwin,
        );

    // 4. Initialize Plugin
    await _notificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (details) {
        // Handle notification tap logic here if needed
      },
    );
  }

  Future<void> requestPermissions() async {
    if (Platform.isAndroid) {
      final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
          _notificationsPlugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >();

      if (androidImplementation != null) {
        final bool? grantedNotification = await androidImplementation
            .requestNotificationsPermission();
        final bool? grantedAlarm = await androidImplementation
            .requestExactAlarmsPermission();
        log(
          'Permissions -> Notification: $grantedNotification, Alarm: $grantedAlarm',
        );
      }
    } else if (Platform.isIOS) {
      await _notificationsPlugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    }
  }

  Future<void> scheduleDailyNotification({
    int hour = 20,
    int minute = 0,
  }) async {
    // Cancel old notifications to ensure fresh schedule
    await _notificationsPlugin.cancelAll();

    final scheduledDate = _nextInstanceOfTime(hour, minute);
    final now = tz.TZDateTime.now(tz.local);

    log('Current Time: $now');
    log('Scheduling daily notification for: $scheduledDate');

    await _notificationsPlugin.zonedSchedule(
      0, // ID
      'Plan your tomorrow! 📝', // Title
      'Take a moment to check your tasks and goals for tomorrow.', // Body
      scheduledDate,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_wrapper_final', // Final Channel ID
          'Daily Reminder',
          channelDescription: 'Daily reminder to plan tasks',
          importance: Importance.max,
          priority: Priority.high,
          ticker: 'ticker',
          icon: 'ic_notification',
          enableLights: true,
          enableVibration: true,
          playSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }
}
