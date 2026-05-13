import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:portfolio_app/core/constants/app_colors.dart';
import 'package:portfolio_app/core/di/injection_container.dart';
import '../../domain/entities/emotion_result.dart';
import '../controllers/emotion_recognition_controller.dart';

class EmotionRecognitionPage extends StatefulWidget {
  const EmotionRecognitionPage({super.key});

  @override
  State<EmotionRecognitionPage> createState() => _EmotionRecognitionPageState();
}

class _EmotionRecognitionPageState extends State<EmotionRecognitionPage>
    with SingleTickerProviderStateMixin {
  late final EmotionRecognitionController _controller;
  late final AnimationController _pulseController;
  EmotionType? _lastEmotion;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _controller = sl<EmotionRecognitionController>();
    _controller.addListener(_onControllerUpdate);
    _controller.initialize();
  }

  void _onControllerUpdate() {
    final emotion = _controller.result.emotion;
    if (emotion != _lastEmotion && _controller.result.hasEmotion) {
      _lastEmotion = emotion;
      _pulseController.forward(from: 0);
    }
    setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerUpdate);
    _controller.dispose();
    _pulseController.dispose();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    super.dispose();
  }

  Color _emotionColor(EmotionType emotion) => switch (emotion) {
    EmotionType.feliz => const Color(0xFFFFD700),
    EmotionType.normal => const Color(0xFF80CBC4),
    EmotionType.enojado => const Color(0xFFEF5350),
    EmotionType.noFace => Colors.white54,
    EmotionType.scanning => Colors.white38,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Reconocimiento Emocional'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.onBackground,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(child: _buildCameraView()),
          _buildEmotionPanel(),
        ],
      ),
    );
  }

  Widget _buildCameraView() {
    if (_controller.isInitializing) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }
    if (_controller.hasError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.no_photography,
              size: 80,
              color: AppColors.onBackgroundMuted,
            ),
            const SizedBox(height: 16),
            const Text(
              'Sin acceso a cámara.\nVerifica los permisos en Ajustes.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.onBackground, fontSize: 16),
            ),
          ],
        ),
      );
    }
    if (!_controller.isInitialized || _controller.rawController == null) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    final result = _controller.result;
    final color = _emotionColor(result.emotion);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          fit: StackFit.expand,
          children: [
            CameraPreview(_controller.rawController!),
            // Emotion border glow
            AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: result.hasEmotion
                      ? color.withValues(alpha: 0.8)
                      : Colors.white24,
                  width: result.hasEmotion ? 3 : 1,
                ),
              ),
            ),
            // Switch camera button
            if (_controller.canSwitchCamera)
              Positioned(
                top: 10,
                right: 10,
                child: GestureDetector(
                  onTap: _controller.switchCamera,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: const Icon(
                      Icons.cameraswitch,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                ),
              ),
            // Scan hint when no face
            if (!result.hasEmotion)
              Align(
                alignment: Alignment.center,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${result.emoji}  ${result.label}',
                    style: const TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmotionPanel() {
    final result = _controller.result;
    final color = _emotionColor(result.emotion);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: result.hasEmotion
              ? color.withValues(alpha: 0.5)
              : Colors.white12,
          width: 1.5,
        ),
        boxShadow: result.hasEmotion
            ? [
                BoxShadow(
                  color: color.withValues(alpha: 0.15),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ]
            : [],
      ),
      child: Row(
        children: [
          ScaleTransition(
            scale: Tween<double>(begin: 1.0, end: 1.4).animate(
              CurvedAnimation(
                parent: _pulseController,
                curve: Curves.elasticOut,
              ),
            ),
            child: Text(result.emoji, style: const TextStyle(fontSize: 52)),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.3),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child: Text(
                    result.label,
                    key: ValueKey(result.emotion),
                    style: TextStyle(
                      color: result.hasEmotion ? color : Colors.white54,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (result.hasEmotion && result.confidence > 0) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: result.confidence.clamp(0.0, 1.0),
                            backgroundColor: Colors.white12,
                            valueColor: AlwaysStoppedAnimation<Color>(color),
                            minHeight: 6,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '${(result.confidence * 100).toStringAsFixed(0)}%',
                        style: TextStyle(
                          color: color,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
