import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_app/features/timer/data/repositories/timer_repository_impl.dart';
import 'package:portfolio_app/features/timer/domain/entities/timer_config.dart';

import '../../../helpers/test_fakes.dart';

void main() {
  late FakeNotificationDatasource datasource;
  late TimerRepositoryImpl repository;

  setUp(() {
    datasource = FakeNotificationDatasource();
    repository = TimerRepositoryImpl(datasource);
  });

  group('TimerRepositoryImpl', () {
    test('scheduleNotification programa para ahora + minutos configurados',
        () async {
      final before = DateTime.now();

      await repository.scheduleNotification(const TimerConfig(minutes: 5));

      final after = DateTime.now();
      final call = datasource.scheduled.single;
      expect(
        call.scheduledTime.isAfter(before.add(const Duration(minutes: 4))),
        isTrue,
      );
      expect(
        call.scheduledTime.isBefore(after.add(const Duration(minutes: 6))),
        isTrue,
      );
    });

    test('scheduleNotification usa singular para 1 minuto', () async {
      await repository.scheduleNotification(const TimerConfig(minutes: 1));

      final call = datasource.scheduled.single;
      expect(call.title, '¡Tiempo completado!');
      expect(call.body, contains('1 minuto ha finalizado'));
      expect(call.body, isNot(contains('minutos')));
    });

    test('scheduleNotification usa plural para varios minutos', () async {
      await repository.scheduleNotification(const TimerConfig(minutes: 10));

      expect(
        datasource.scheduled.single.body,
        contains('10 minutos ha finalizado'),
      );
    });

    test('cancelNotification cancela el mismo id que se programó', () async {
      await repository.scheduleNotification(const TimerConfig(minutes: 2));

      await repository.cancelNotification();

      expect(datasource.cancelled.single, datasource.scheduled.single.id);
    });

    test('requestPermissions delega en el datasource', () async {
      await repository.requestPermissions();

      expect(datasource.permissionRequests, 1);
    });
  });
}
