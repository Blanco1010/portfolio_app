import 'package:flutter/material.dart';
import 'package:portfolio_app/core/constants/app_colors.dart';
import 'package:portfolio_app/core/constants/app_strings.dart';
import 'package:portfolio_app/core/di/injection_container.dart';
import '../controllers/fingerprint_controller.dart';

class FingerprintScanPage extends StatefulWidget {
  const FingerprintScanPage({super.key});

  @override
  State<FingerprintScanPage> createState() => _FingerprintScanPageState();
}

class _FingerprintScanPageState extends State<FingerprintScanPage> {
  late final FingerprintController _controller;
  final TextEditingController _titleController = TextEditingController();
  bool _isScanning = false;
  String _statusMessage = AppStrings.fingerprintScanSensor;

  @override
  void initState() {
    super.initState();
    _controller = sl<FingerprintController>();
    _titleController.text =
        'Huella ${DateTime.now().day}/${DateTime.now().month}';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _scan() async {
    if (_isScanning) return;

    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingresa un título para la huella')),
      );
      return;
    }

    setState(() {
      _isScanning = true;
      _statusMessage = 'Escaneando...';
    });

    final success = await _controller.scanAndSave(title);

    if (mounted) {
      setState(() {
        _isScanning = false;
        _statusMessage = success
            ? AppStrings.fingerprintScanSuccess
            : AppStrings.fingerprintAuthFailed;
      });

      if (success) {
        await Future.delayed(const Duration(milliseconds: 800));
        if (mounted) Navigator.pop(context, true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(AppStrings.fingerprintScan),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(
              Icons.fingerprint,
              size: 120,
              color: _isScanning
                  ? AppColors.primary
                  : AppColors.onBackground.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 32),
            Text(
              _statusMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                color: AppColors.onBackground,
              ),
            ),
            const SizedBox(height: 40),
            TextField(
              controller: _titleController,
              style: const TextStyle(color: AppColors.onBackground),
              decoration: InputDecoration(
                labelText: 'Título de la huella',
                labelStyle: const TextStyle(color: AppColors.onBackgroundMuted),
                prefixIcon: const Icon(
                  Icons.label,
                  color: AppColors.onBackgroundMuted,
                ),
                border: OutlineInputBorder(
                  borderSide: const BorderSide(color: AppColors.borderMuted),
                  borderRadius: BorderRadius.circular(12),
                ),
                enabledBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: AppColors.borderMuted),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: _isScanning ? null : _scan,
              icon: _isScanning
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.fingerprint, color: Colors.white),
              label: Text(
                _isScanning ? 'Escaneando...' : 'Escanear huella',
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
