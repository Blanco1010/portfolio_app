import 'package:flutter/material.dart';
import 'package:portfolio_app/core/constants/app_colors.dart';
import 'package:portfolio_app/core/constants/app_strings.dart';
import '../../../camera/presentation/pages/camera_page.dart';
import '../../../fingerprint/presentation/pages/fingerprint_management_page.dart';
import '../../../animal_recognition/presentation/pages/animal_recognition_page.dart';
import '../../../timer/presentation/pages/background_timer_page.dart';
import '../../../emotion_recognition/presentation/pages/emotion_recognition_page.dart';
import '../../../ecommerce/presentation/pages/ecommerce_page.dart';
import '../../../ecommerce/presentation/pages/admin_products_page.dart';
import '../widgets/menu_button_widget.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(AppStrings.appTitle),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              const Text(
                AppStrings.homeTitle,
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: AppColors.onBackground,
                ),
              ),
              const SizedBox(height: 40),
              MenuButtonWidget(
                icon: Icons.camera_alt,
                title: AppStrings.cameraTitle,
                subtitle: AppStrings.cameraSubtitle,
                onTap: () => _navigate(context, const CameraPage()),
              ),
              const SizedBox(height: 20),
              MenuButtonWidget(
                icon: Icons.fingerprint,
                title: AppStrings.fingerprintTitle,
                subtitle: AppStrings.fingerprintSubtitle,
                onTap: () =>
                    _navigate(context, const FingerprintManagementPage()),
              ),
              const SizedBox(height: 20),
              MenuButtonWidget(
                icon: Icons.pets,
                title: AppStrings.animalTitle,
                subtitle: AppStrings.animalSubtitle,
                onTap: () => _navigate(context, const AnimalRecognitionPage()),
              ),
              const SizedBox(height: 20),
              MenuButtonWidget(
                icon: Icons.timer,
                title: AppStrings.timerTitle,
                subtitle: AppStrings.timerSubtitle,
                onTap: () => _navigate(context, const BackgroundTimerPage()),
              ),
              const SizedBox(height: 20),
              MenuButtonWidget(
                icon: Icons.sentiment_satisfied_alt,
                title: AppStrings.emotionTitle,
                subtitle: AppStrings.emotionSubtitle,
                onTap: () => _navigate(context, const EmotionRecognitionPage()),
              ),
              const SizedBox(height: 20),
              MenuButtonWidget(
                icon: Icons.shopping_cart,
                title: AppStrings.ecommerceTitle,
                subtitle: AppStrings.ecommerceSubtitle,
                onTap: () => _navigate(context, const EcommercePage()),
              ),
              const SizedBox(height: 20),
              MenuButtonWidget(
                icon: Icons.admin_panel_settings,
                title: AppStrings.adminTitle,
                subtitle: AppStrings.adminSubtitle,
                onTap: () => _navigate(context, const AdminProductsPage()),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  void _navigate(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }
}
