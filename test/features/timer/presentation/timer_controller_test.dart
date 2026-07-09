import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_app/features/timer/domain/usecases/cancel_timer_usecase.dart';
import 'package:portfolio_app/features/timer/domain/usecases/start_timer_usecase.dart';
import 'package:portfolio_app/features/timer/presentation/controllers/timer_controller.dart';

import '../../../helpers/test_fakes.dart';

void main() {
  late FakeTimerRepository repository;

  TimerController buildController() => TimerController(
        startTimer: StartTimerUseCase(repository),
        cancelTimer: CancelTimerUseCase(repository),
      );

  setUp(() {
    repository = FakeTimerRepository();
  });

  group('TimerController.start', () {
    test('programa la notificación e inicia la cuenta regresiva', () {
      fakeAsync((async) {
        final controller = buildController();

        controller.start(2);
        async.flushMicrotasks();

        expect(repository.scheduledConfigs.single.minutes, 2);
        expect(controller.isRunning, isTrue);
        expect(controller.isCompleted, isFalse);
        expect(controller.remainingSeconds, 120);
        expect(controller.formattedTime, '02:00');

        controller.dispose();
      });
    });

    test('descuenta un segundo por tick', () {
      fakeAsync((async) {
        final controller = buildController();

        controller.start(2);
        async.flushMicrotasks();
        async.elapse(const Duration(seconds: 45));

        expect(controller.remainingSeconds, 75);
        expect(controller.formattedTime, '01:15');

        controller.dispose();
      });
    });

    test('marca completado al agotar el tiempo', () {
      fakeAsync((async) {
        final controller = buildController();

        controller.start(1);
        async.flushMicrotasks();
        // 60 ticks llevan el contador a 0; el tick siguiente marca completado.
        async.elapse(const Duration(seconds: 61));

        expect(controller.isRunning, isFalse);
        expect(controller.isCompleted, isTrue);
        expect(controller.remainingSeconds, 0);
        expect(controller.formattedTime, '00:00');

        controller.dispose();
      });
    });
  });

  group('TimerController.cancel', () {
    test('cancela la notificación y reinicia el estado', () {
      fakeAsync((async) {
        final controller = buildController();

        controller.start(1);
        async.flushMicrotasks();
        async.elapse(const Duration(seconds: 10));

        controller.cancel();
        async.flushMicrotasks();

        expect(repository.cancelCount, 1);
        expect(controller.isRunning, isFalse);
        expect(controller.isCompleted, isFalse);
        expect(controller.remainingSeconds, 0);

        // El contador no debe seguir corriendo tras cancelar.
        async.elapse(const Duration(seconds: 5));
        expect(controller.remainingSeconds, 0);

        controller.dispose();
      });
    });
  });

  group('TimerController.formattedTime', () {
    test('formatea minutos y segundos con dos dígitos', () {
      fakeAsync((async) {
        final controller = buildController();

        controller.start(10);
        async.flushMicrotasks();
        async.elapse(const Duration(seconds: 61));

        // 600 - 61 = 539 segundos = 08:59
        expect(controller.formattedTime, '08:59');

        controller.dispose();
      });
    });
  });
}
