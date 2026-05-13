import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:portfolio_app/core/constants/app_colors.dart';
import 'package:portfolio_app/core/constants/app_strings.dart';
import 'package:portfolio_app/core/di/injection_container.dart';
import '../../domain/entities/animal_result.dart';
import '../controllers/animal_recognition_controller.dart';

class AnimalRecognitionPage extends StatefulWidget {
  const AnimalRecognitionPage({super.key});

  @override
  State<AnimalRecognitionPage> createState() => _AnimalRecognitionPageState();
}

class _AnimalRecognitionPageState extends State<AnimalRecognitionPage> {
  late final AnimalRecognitionController _controller;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    _controller = sl<AnimalRecognitionController>();
    _controller.initialize();
    _controller.addListener(() => setState(() {}));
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

  Future<void> _pickFromGallery() async {
    final xfile = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 90,
    );
    if (xfile == null) return;
    await _controller.classifyFromGallery(File(xfile.path));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(AppStrings.animalTitle),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.onBackground,
        elevation: 0,
      ),
      body: Column(
        children: [
          _ModeToggle(
            selected: _controller.selectedMode,
            onChanged: _controller.setMode,
          ),
          Expanded(
            child: _controller.selectedMode == 0
                ? _buildCameraView()
                : _buildGalleryView(),
          ),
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
    if (_controller.cameraError) {
      return _buildMessage(
        Icons.no_photography,
        'Sin acceso a cámara.\nVerifica los permisos en Ajustes.',
      );
    }
    if (!_controller.isCameraInitialized || _controller.rawController == null) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Colors.white),
            SizedBox(height: 16),
            Text(
              'Iniciando cámara...',
              style: TextStyle(color: Colors.white70),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CameraPreview(_controller.rawController!),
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
                ],
              ),
            ),
          ),
        ),
        _ResultPanel(result: _controller.cameraResult),
        const Padding(
          padding: EdgeInsets.only(bottom: 14),
          child: Text(
            'Apunta directamente al animal',
            style: TextStyle(color: Colors.white38, fontSize: 11),
          ),
        ),
      ],
    );
  }

  Widget _buildGalleryView() {
    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _controller.galleryImage != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      _controller.galleryImage!,
                      fit: BoxFit.contain,
                      width: double.infinity,
                    ),
                  )
                : _buildPlaceholder(),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _controller.galleryResult.isAnalyzing
                  ? null
                  : _pickFromGallery,
              icon: _controller.galleryResult.isAnalyzing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.black,
                      ),
                    )
                  : const Icon(Icons.photo_library),
              label: Text(
                _controller.galleryResult.isAnalyzing
                    ? 'Analizando...'
                    : 'Seleccionar de Galería',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
                disabledBackgroundColor: Colors.white38,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ),
        _ResultPanel(result: _controller.galleryResult),
        const SizedBox(height: 14),
      ],
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.white24, width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.pets, color: Colors.white38, size: 64),
            SizedBox(height: 12),
            Text(
              'Selecciona una foto\nde un perro o gato',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white38, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessage(IconData icon, String text) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white38, size: 64),
            const SizedBox(height: 16),
            Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white54, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

// ---- Reusable Widgets ----

class _ModeToggle extends StatelessWidget {
  final int selected;
  final void Function(int) onChanged;

  const _ModeToggle({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
      child: Row(
        children: [
          Expanded(
            child: _ModeButton(
              icon: Icons.videocam,
              label: 'Cámara en vivo',
              selected: selected == 0,
              onTap: () => onChanged(0),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _ModeButton(
              icon: Icons.photo_library,
              label: 'Galería',
              selected: selected == 1,
              onTap: () => onChanged(1),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ModeButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white38),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: selected ? Colors.black : Colors.white70,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.black : Colors.white70,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultPanel extends StatelessWidget {
  final AnimalResult result;

  const _ResultPanel({required this.result});

  @override
  Widget build(BuildContext context) {
    final Color panelColor;
    final IconData panelIcon;

    if (result.isDog) {
      panelColor = Colors.orange.shade800;
      panelIcon = Icons.pets;
    } else if (result.isCat) {
      panelColor = Colors.purple.shade700;
      panelIcon = Icons.pets;
    } else if (result.isAnalyzing) {
      panelColor = Colors.white12;
      panelIcon = Icons.hourglass_top;
    } else {
      panelColor = Colors.white12;
      panelIcon = Icons.help_outline;
    }

    final displayLabel = result.label.isEmpty
        ? (result.isAnalyzing ? 'Analizando...' : 'Apunta a un animal')
        : result.label;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
        decoration: BoxDecoration(
          color: panelColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(panelIcon, color: Colors.white, size: 30),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    displayLabel,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (result.sublabel != null &&
                      result.sublabel!.isNotEmpty &&
                      result.confidence > 0) ...[
                    const SizedBox(height: 2),
                    Text(
                      '${result.sublabel}  -  '
                      '${(result.confidence * 100).toStringAsFixed(0)}%',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
