import '../entities/timer_config.dart';
import '../repositories/timer_repository.dart';

class StartTimerUseCase {
  final TimerRepository _repository;

  const StartTimerUseCase(this._repository);

  Future<void> call(TimerConfig config) async {
    await _repository.requestPermissions();
    await _repository.scheduleNotification(config);
  }
}
