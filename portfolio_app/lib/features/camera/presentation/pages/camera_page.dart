import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:portfolio_app/core/constants/app_colors.dart';
import 'package:portfolio_app/core/constants/app_strings.dart';
import 'package:portfolio_app/core/di/injection_container.dart';
import '../controllers/camera_controller.dart';

class CameraPage extends StatefulWidget {
  const CameraPage({super.key});

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> {
  late final DocumentScannerController _controller;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    _controller = sl<DocumentScannerController>();
    _controller.initialize();
  }

  @override
  void dispose() {
    _controller.dispose();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(AppStrings.cameraTitle),
        backgroundColor: AppColors.background,
      ),
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          if (_controller.isLoading) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.white),
            );
          }
          if (!_controller.hasPermission) {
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
                    AppStrings.cameraPermissionDenied,
                    style: TextStyle(
                      color: AppColors.onBackground,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => openAppSettings(),
                    child: const Text('Abrir configuración'),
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
          final result = _controller.scanResult;
          final borderColor = result.isDocument
              ? AppColors.success
              : result.quality >= 50
              ? Colors.orange
              : AppColors.onBackground;
          return Stack(
            children: [
              Center(
                child: AspectRatio(
                  aspectRatio: _controller.rawController!.value.aspectRatio,
                  child: CameraPreview(_controller.rawController!),
                ),
              ),
              if (_controller.canSwitchCamera)
                Positioned(
                  top: 12,
                  right: 12,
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
              Center(
                child: AspectRatio(
                  aspectRatio: _controller.rawController!.value.aspectRatio,
                  child: Container(
                    margin: const EdgeInsets.all(40),
                    decoration: BoxDecoration(
                      border: Border.all(color: borderColor, width: 4),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: result.isDocument
                        ? null
                        : Center(
                            child: Text(
                              result.message,
                              style: const TextStyle(
                                color: AppColors.onBackground,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                backgroundColor: Colors.black54,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                  ),
                ),
              ),
              Positioned(
                bottom: 20,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      result.message,
                      style: TextStyle(
                        color: borderColor,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void openAppSettings() {
    // Delegates to permission_handler
    // ignore: invalid_use_of_visible_for_testing_member
    SystemChannels.platform.invokeMethod<void>('SystemNavigator.pop');
  }
}
