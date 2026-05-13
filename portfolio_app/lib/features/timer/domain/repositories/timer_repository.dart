import '../entities/timer_config.dart';

abstract interface class TimerRepository {
  Future<void> scheduleNotification(TimerConfig config);
  Future<void> cancelNotification();
  Future<void> requestPermissions();
}
