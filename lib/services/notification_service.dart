import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/models.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static Future<void> init() async {
    if (_initialized) return;
    tz.initializeTimeZones();
    const androidInit = AndroidInitializationSettings('@mipmap/launcher_icon');
    const settings = InitializationSettings(android: androidInit);
    await _plugin.initialize(settings);
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    _initialized = true;
  }

  static Future<void> scheduleDocumentAlerts(ShooterDocument doc) async {
    if (doc.expirationDate == null) return;
    await init();

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'doc_expiration',
        'Alertas de Vencimento',
        channelDescription: 'Lembretes de vencimento de CR, CRAF e Guias',
        importance: Importance.high,
        priority: Priority.high,
      ),
    );

    final baseId = (doc.title.hashCode.abs() % 100000) * 10;
    for (final daysBefore in [30, 15, 7]) {
      final targetDate =
          doc.expirationDate!.subtract(Duration(days: daysBefore));
      if (targetDate.isAfter(DateTime.now())) {
        final tzDate = tz.TZDateTime.from(
          DateTime(targetDate.year, targetDate.month, targetDate.day, 9, 0),
          tz.local,
        );
        await _plugin.zonedSchedule(
          baseId + daysBefore,
          'Documento a vencer ($daysBefore dias)',
          '${doc.title} (${doc.type}) vence em breve.',
          tzDate,
          details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
      }
    }
  }
}
