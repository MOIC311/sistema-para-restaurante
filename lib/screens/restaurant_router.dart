import 'package:flutter/material.dart';

import '../controllers/restaurant_controller.dart';
import 'restaurant_home_screen.dart';
import 'welcome_screen.dart';

/// Decide si muestra bienvenida o la pantalla principal del perfil activo.
class RestaurantRouter extends StatelessWidget {
  const RestaurantRouter({super.key, required this.controller});

  final RestaurantController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final role = controller.currentRole;
        if (role == null) {
          return WelcomeScreen(
            roles: controller.roles,
            onEnter: controller.selectRole,
          );
        }
        return RestaurantHomeScreen(
          controller: controller,
          role: role,
          onSignOut: controller.signOut,
        );
      },
    );
  }
}
