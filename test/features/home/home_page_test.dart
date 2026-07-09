import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_app/core/constants/app_strings.dart';
import 'package:portfolio_app/features/home/presentation/pages/home_page.dart';
import 'package:portfolio_app/features/home/presentation/widgets/menu_button_widget.dart';

void main() {
  group('HomePage', () {
    testWidgets('muestra el título y las 7 opciones del menú', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: HomePage()));

      expect(find.text(AppStrings.homeTitle), findsOneWidget);
      expect(find.byType(MenuButtonWidget), findsNWidgets(7));

      expect(find.text(AppStrings.cameraTitle), findsOneWidget);
      expect(find.text(AppStrings.fingerprintTitle), findsOneWidget);
      expect(find.text(AppStrings.animalTitle), findsOneWidget);
      expect(find.text(AppStrings.timerTitle), findsOneWidget);
      expect(find.text(AppStrings.emotionTitle), findsOneWidget);
      expect(find.text(AppStrings.ecommerceTitle), findsOneWidget);
      expect(find.text(AppStrings.adminTitle), findsOneWidget);
    });
  });

  group('MenuButtonWidget', () {
    testWidgets('muestra icono, título y subtítulo, y responde al tap',
        (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MenuButtonWidget(
              icon: Icons.star,
              title: 'Título de prueba',
              subtitle: 'Subtítulo de prueba',
              onTap: () => tapped = true,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.star), findsOneWidget);
      expect(find.text('Título de prueba'), findsOneWidget);
      expect(find.text('Subtítulo de prueba'), findsOneWidget);

      await tester.tap(find.byType(MenuButtonWidget));
      expect(tapped, isTrue);
    });
  });
}
