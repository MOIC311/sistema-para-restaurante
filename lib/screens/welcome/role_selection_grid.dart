import 'package:flutter/material.dart';

import '../../models/restaurant_models.dart';
import '../../shared/app_sizer.dart';
import 'role_badge.dart';

/// Ordena las tarjetas de perfil y reporta la selección del usuario.
class RoleSelectionGrid extends StatelessWidget {
  const RoleSelectionGrid({
    super.key,
    required this.roles,
    required this.selectedRole,
    required this.onSelected,
    required this.compact,
  });

  final List<UserRole> roles;
  final UserRole selectedRole;
  final ValueChanged<UserRole> onSelected;
  final bool compact;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: AppSizer.w(compact ? 8 : 18),
    runSpacing: AppSizer.h(compact ? 10 : 18),
    children: roles
        .map(
          (role) => RoleBadge(
            role: role,
            selected: role == selectedRole,
            onTap: () => onSelected(role),
            compact: compact,
          ),
        )
        .toList(),
  );
}
