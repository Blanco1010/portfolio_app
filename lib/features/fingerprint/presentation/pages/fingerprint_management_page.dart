import 'package:flutter/material.dart';
import 'package:portfolio_app/core/constants/app_colors.dart';
import 'package:portfolio_app/core/constants/app_strings.dart';
import 'package:portfolio_app/core/di/injection_container.dart';
import '../controllers/fingerprint_controller.dart';
import 'fingerprint_scan_page.dart';

class FingerprintManagementPage extends StatefulWidget {
  const FingerprintManagementPage({super.key});

  @override
  State<FingerprintManagementPage> createState() =>
      _FingerprintManagementPageState();
}

class _FingerprintManagementPageState extends State<FingerprintManagementPage> {
  late final FingerprintController _controller;

  @override
  void initState() {
    super.initState();
    _controller = sl<FingerprintController>();
    _controller.loadFingerprints();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _confirmDelete(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: const Text(AppStrings.confirmDelete),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              AppStrings.delete,
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await _controller.deleteFingerprint(id);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text(AppStrings.deleted)));
      }
    }
  }

  Future<void> _editTitle(
    String currentTitle,
    void Function(String) onSave,
  ) async {
    final ctrl = TextEditingController(text: currentTitle);
    final newTitle = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.edit),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            labelText: 'Título',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, ctrl.text),
            child: const Text(AppStrings.save),
          ),
        ],
      ),
    );
    if (newTitle != null && newTitle.isNotEmpty && newTitle != currentTitle) {
      onSave(newTitle);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text(AppStrings.titleUpdated)));
      }
    }
  }

  Future<void> _verifyFingerprint(String storedHash, String title) async {
    final isMatch = await _controller.verifyFingerprint(storedHash);
    if (mounted) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Row(
            children: [
              Icon(
                isMatch ? Icons.check_circle : Icons.cancel,
                color: isMatch ? AppColors.success : AppColors.error,
                size: 30,
              ),
              const SizedBox(width: 10),
              Text(isMatch ? '¡Coincide!' : 'No coincide'),
            ],
          ),
          content: Text(
            isMatch
                ? 'La huella escaneada coincide con "$title"'
                : 'La huella escaneada NO coincide con "$title"',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(AppStrings.close),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(AppStrings.fingerprintManagement),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          if (_controller.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (_controller.fingerprints.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.fingerprint,
                    size: 100,
                    color: AppColors.onBackground.withValues(alpha: 0.3),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    AppStrings.fingerprintEmpty,
                    style: TextStyle(
                      fontSize: 18,
                      color: AppColors.onBackground.withValues(alpha: 0.7),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    AppStrings.fingerprintAdd,
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.onBackground.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _controller.fingerprints.length,
            itemBuilder: (context, index) {
              final fp = _controller.fingerprints[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                color: AppColors.surface,
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.primary,
                    child: Icon(Icons.fingerprint, color: Colors.white),
                  ),
                  title: Text(
                    fp.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.onBackground,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(
                        'Creada: ${_formatDate(fp.createdAt)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.onBackground.withValues(alpha: 0.6),
                        ),
                      ),
                      if (fp.createdAt != fp.updatedAt)
                        Text(
                          'Actualizada: ${_formatDate(fp.updatedAt)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.onBackground.withValues(
                              alpha: 0.6,
                            ),
                          ),
                        ),
                    ],
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      switch (value) {
                        case 'edit':
                          _editTitle(
                            fp.title,
                            (newTitle) => _controller.updateTitle(fp, newTitle),
                          );
                        case 'verify':
                          _verifyFingerprint(fp.fingerprintHash, fp.title);
                        case 'delete':
                          _confirmDelete(fp.id);
                      }
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit, size: 20),
                            SizedBox(width: 8),
                            Text(AppStrings.edit),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'verify',
                        child: Row(
                          children: [
                            Icon(Icons.verified_user, size: 20),
                            SizedBox(width: 8),
                            Text(AppStrings.verify),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(
                              Icons.delete,
                              size: 20,
                              color: AppColors.error,
                            ),
                            SizedBox(width: 8),
                            Text(
                              AppStrings.delete,
                              style: TextStyle(color: AppColors.error),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final saved = await Navigator.push<bool>(
            context,
            MaterialPageRoute(
              builder: (context) => const FingerprintScanPage(),
            ),
          );
          if (saved == true) _controller.loadFingerprints();
        },
        icon: const Icon(Icons.add),
        label: const Text('Escanear huella'),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} '
        '${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}
