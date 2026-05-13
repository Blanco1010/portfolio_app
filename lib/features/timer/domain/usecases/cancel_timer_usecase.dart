import '../repositories/timer_repository.dart';

class CancelTimerUseCase {
  final TimerRepository _repository;

  const CancelTimerUseCase(this._repository);

  Future<void> call() => _repository.cancelNotification();
}
