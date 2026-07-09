import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_app/features/timer/domain/entities/timer_config.dart';
import 'package:portfolio_app/features/timer/domain/usecases/cancel_timer_usecase.dart';
import 'package:portfolio_app/features/timer/domain/usecases/start_timer_usecase.dart';

import '../../../helpers/test_fakes.dart';

void main() {
  late FakeTimerRepository repository;

  setUp(() {
    repository = FakeTimerRepository();
  });

  group('StartTimerUseCase', () {
    test('pide permisos antes de programar la notificación', () async {
      await StartTimerUseCase(repository)(const TimerConfig(minutes: 3));

      expect(
        repository.callOrder,
        ['requestPermissions', 'scheduleNotification'],
      );
      expect(repository.scheduledConfigs.single.minutes, 3);
    });
  });

  group('CancelTimerUseCase', () {
    test('delega en repository.cancelNotification', () async {
      await CancelTimerUseCase(repository)();

      expect(repository.callOrder, ['cancelNotification']);
      expect(repository.cancelCount, 1);
    });
  });
}
