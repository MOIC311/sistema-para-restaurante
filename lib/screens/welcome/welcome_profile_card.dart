import 'package:flutter/material.dart';

import '../../models/restaurant_models.dart';
import '../../shared/app_colors.dart';
import '../../shared/app_sizer.dart';
import 'role_selection_grid.dart';

/// Muestra el selector de perfil, su descripción y la acción de entrada.
class WelcomeProfileCard extends StatelessWidget {
  const WelcomeProfileCard({
    super.key,
    required this.roles,
    required this.selectedRole,
    required this.onRoleSelected,
    required this.onEnter,
    required this.compact,
  });

  final List<UserRole> roles;
  final UserRole selectedRole;
  final ValueChanged<UserRole> onRoleSelected;
  final VoidCallback onEnter;
  final bool compact;

  @override
  Widget build(BuildContext context) => Container(
    // Ajusta esta anchura y el padding para redistribuir el panel principal.
    width: compact
        ? double.infinity
        : AppSizer.w(520).clamp(520, 620).toDouble(),
    padding: EdgeInsets.all(AppSizer.w(28).clamp(28, 38).toDouble()),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.09),
      borderRadius: BorderRadius.circular(
        AppSizer.w(24).clamp(20, 32).toDouble(),
      ),
      border: Border.all(color: Colors.white24),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Bienvenido',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: AppSizer.h(10)),
        const Text(
          'Selecciona tu perfil para continuar',
          style: TextStyle(color: Colors.white70),
        ),
        SizedBox(height: AppSizer.h(16)),
        RoleSelectionGrid(
          roles: roles,
          selectedRole: selectedRole,
          onSelected: onRoleSelected,
          compact: compact,
        ),
        SizedBox(height: AppSizer.h(20)),
        FilledButton.icon(
          onPressed: onEnter,
          icon: Icon(Icons.login, size: AppSizer.sp(20)),
          label: const Text('Ingresar'),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.orangeLight,
            foregroundColor: AppColors.ink,
            // Ajusta este alto si necesitas redistribuir el botón principal.
            padding: EdgeInsets.symmetric(vertical: AppSizer.h(20)),
          ),
        ),
      ],
    ),
  );
}
