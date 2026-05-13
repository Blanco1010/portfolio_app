import 'package:flutter/material.dart';
import 'package:portfolio_app/core/constants/app_colors.dart';
import 'package:portfolio_app/core/constants/app_strings.dart';
import 'package:portfolio_app/core/di/injection_container.dart';
import '../controllers/timer_controller.dart';

class BackgroundTimerPage extends StatefulWidget {
  const BackgroundTimerPage({super.key});

  @override
  State<BackgroundTimerPage> createState() => _BackgroundTimerPageState();
}

class _BackgroundTimerPageState extends State<BackgroundTimerPage> {
  late final TimerController _controller;
  final TextEditingController _minutesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller = sl<TimerController>();
  }

  @override
  void dispose() {
    _minutesController.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _startTimer() async {
    final minutes = int.tryParse(_minutesController.text.trim());
    if (minutes == null || minutes <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ingresa una cantidad válida de minutos'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    await _controller.start(minutes);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(AppStrings.timerBackground),
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.onBackground),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: ListenableBuilder(
          listenable: _controller,
          builder: (context, _) =>
              _controller.isRunning || _controller.isCompleted
              ? _buildRunningState()
              : _buildSetupState(),
        ),
      ),
    );
  }

  Widget _buildSetupState() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 20),
        const Text(
          AppStrings.timerConfigure,
          style: TextStyle(
            color: AppColors.onBackground,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'La notificación llegará aunque cierres la app.',
          style: TextStyle(
            color: AppColors.onBackground.withValues(alpha: 0.55),
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 40),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white54, width: 1.5),
            borderRadius: BorderRadius.circular(12),
          ),
          child: TextField(
            controller: _minutesController,
            keyboardType: TextInputType.number,
            style: const TextStyle(color: AppColors.onBackground, fontSize: 20),
            textAlign: TextAlign.center,
            decoration: const InputDecoration(
              hintText: 'Ingresa minutos',
              hintStyle: TextStyle(color: Colors.white38),
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(18),
              suffixText: 'min',
              suffixStyle: TextStyle(color: Colors.white54, fontSize: 16),
            ),
          ),
        ),
        const SizedBox(height: 32),
        ElevatedButton.icon(
          onPressed: _startTimer,
          icon: const Icon(Icons.timer, color: AppColors.onBackground),
          label: const Text(
            'Iniciar Temporizador',
            style: TextStyle(color: AppColors.onBackground, fontSize: 16),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue.shade800,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        const SizedBox(height: 32),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white24, width: 1),
          ),
          child: Row(
            children: [
              const Icon(Icons.info_outline, color: Colors.white54, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'El sistema Android programará una alarma exacta. '
                  'Si cierras la app, seguirás recibiendo la notificación '
                  'al cumplirse el tiempo.',
                  style: TextStyle(
                    color: AppColors.onBackground.withValues(alpha: 0.55),
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRunningState() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
          decoration: BoxDecoration(
            border: Border.all(
              color: _controller.isCompleted
                  ? AppColors.success
                  : AppColors.onBackground,
              width: 2,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              Text(
                _controller.isCompleted
                    ? AppStrings.timerCompleted
                    : AppStrings.timerRunning,
                style: TextStyle(
                  color: _controller.isCompleted
                      ? AppColors.success
                      : AppColors.onBackground,
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                _controller.formattedTime,
                style: const TextStyle(
                  color: AppColors.onBackground,
                  fontSize: 72,
                  fontWeight: FontWeight.bold,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              if (_controller.isCompleted) ...[
                const SizedBox(height: 16),
                const Icon(
                  Icons.check_circle,
                  color: AppColors.success,
                  size: 48,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 32),
        ElevatedButton.icon(
          onPressed: _controller.cancel,
          icon: const Icon(Icons.stop, color: AppColors.onBackground),
          label: const Text(
            'Cancelar Temporizador',
            style: TextStyle(color: AppColors.onBackground, fontSize: 16),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red.shade900,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }
}
