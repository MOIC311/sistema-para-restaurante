import 'package:flutter/material.dart';

import '../../models/restaurant_models.dart';
import '../../shared/app_colors.dart';
import '../../shared/app_sizer.dart';
import '../../shared/role_icons.dart';

/// Muestra una tarjeta seleccionable de perfil en la bienvenida.
class RoleBadge extends StatelessWidget {
  const RoleBadge({
    super.key,
    required this.role,
    required this.selected,
    required this.onTap,
    required this.compact,
  });

  final UserRole role;
  final bool selected;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final size = AppSizer.w(76).clamp(76, 88).toDouble();
    final itemWidth = compact ? 84.0 : 130.0;
    final radius = BorderRadius.circular(AppSizer.w(18).clamp(18, 24));

    return Semantics(
      label: '${role.label}: ${role.description}',
      button: true,
      selected: selected,
      onTap: onTap,
      child: InkWell(
        excludeFromSemantics: true,
        onTap: onTap,
        borderRadius: radius,
        child: SizedBox(
          width: itemWidth,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: size,
                height: AppSizer.h(76).clamp(76, 88).toDouble(),
                decoration: BoxDecoration(
                  color: selected ? AppColors.orangeLight : Colors.white10,
                  borderRadius: radius,
                  border: Border.all(
                    color: selected ? Colors.transparent : Colors.white24,
                  ),
                ),
                child: Icon(
                  roleIcon(role),
                  size: AppSizer.sp(32),
                  color: selected ? AppColors.ink : Colors.white,
                ),
              ),
              SizedBox(height: AppSizer.h(8)),
              Text(
                role.label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: AppSizer.sp(compact ? 13 : 14),
                ),
              ),
              SizedBox(height: AppSizer.h(3)),
              Text(
                role.description,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: AppSizer.sp(compact ? 11 : 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
