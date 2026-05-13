import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import '../../domain/entities/timer_config.dart';
import '../../domain/repositories/timer_repository.dart';

/// Datasource abstraction to allow swapping notification backends (Strategy pattern).
abstract interface class NotificationDatasource {
  Future<void> initialize();
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
  });
  Future<void> cancel(int id);
  Future<void> requestPermissions();
}

class FlutterLocalNotificationsDatasource implements NotificationDatasource {
  late final FlutterLocalNotificationsPlugin _plugin;

  FlutterLocalNotificationsDatasource() {
    _plugin = FlutterLocalNotificationsPlugin();
  }

  FlutterLocalNotificationsPlugin get plugin => _plugin;

  @override
  Future<void> initialize() async {
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );
    await _plugin.initialize(initSettings);
  }

  @override
  Future<void> requestPermissions() async {
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (androidPlugin != null) {
      await androidPlugin.requestNotificationsPermission();
      await androidPlugin.requestExactAlarmsPermission();
    }
  }

  @override
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'timer_channel',
      'Temporizador',
      channelDescription: 'Notificaciones del temporizador en segundo plano',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
    );
    const details = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(),
    );
    final tzScheduled = tz.TZDateTime.from(scheduledTime, tz.local);
    await _plugin.zonedSchedule(
      id,
      title,
      body,
      tzScheduled,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  @override
  Future<void> cancel(int id) => _plugin.cancel(id);
}

/// Repository implementation (Dependency Inversion).
class TimerRepositoryImpl implements TimerRepository {
  static const int _notificationId = 1001;

  final NotificationDatasource _datasource;

  const TimerRepositoryImpl(this._datasource);

  @override
  Future<void> requestPermissions() => _datasource.requestPermissions();

  @override
  Future<void> scheduleNotification(TimerConfig config) async {
    final scheduledTime = DateTime.now().add(Duration(minutes: config.minutes));
    await _datasource.schedule(
      id: _notificationId,
      title: '¡Tiempo completado!',
      body:
          'El temporizador de ${config.minutes} minuto${config.minutes == 1 ? '' : 's'} ha finalizado.',
      scheduledTime: scheduledTime,
    );
  }

  @override
  Future<void> cancelNotification() => _datasource.cancel(_notificationId);
}
