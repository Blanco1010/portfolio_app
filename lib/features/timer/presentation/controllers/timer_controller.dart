import 'dart:async';
import 'package:flutter/material.dart';
import '../../domain/entities/timer_config.dart';
import '../../domain/usecases/start_timer_usecase.dart';
import '../../domain/usecases/cancel_timer_usecase.dart';

class TimerController extends ChangeNotifier {
  final StartTimerUseCase _startTimer;
  final CancelTimerUseCase _cancelTimer;

  TimerController({
    required StartTimerUseCase startTimer,
    required CancelTimerUseCase cancelTimer,
  }) : _startTimer = startTimer,
       _cancelTimer = cancelTimer;

  Timer? _countdownTimer;
  int _remainingSeconds = 0;
  bool _isRunning = false;
  bool _isCompleted = false;

  bool get isRunning => _isRunning;
  bool get isCompleted => _isCompleted;
  int get remainingSeconds => _remainingSeconds;

  String get formattedTime {
    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  Future<void> start(int minutes) async {
    await _startTimer(TimerConfig(minutes: minutes));

    _remainingSeconds = minutes * 60;
    _isRunning = true;
    _isCompleted = false;
    notifyListeners();

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        _remainingSeconds--;
      } else {
        _isRunning = false;
        _isCompleted = true;
        timer.cancel();
      }
      notifyListeners();
    });
  }

  Future<void> cancel() async {
    _countdownTimer?.cancel();
    await _cancelTimer();

    _isRunning = false;
    _isCompleted = false;
    _remainingSeconds = 0;
    notifyListeners();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }
}
