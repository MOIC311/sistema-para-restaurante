import 'package:flutter/material.dart';

import '../../models/restaurant_models.dart';
import '../../shared/app_fonts.dart';
import '../../shared/app_sizer.dart';
import '../../shared/role_icons.dart';

/// Muestra el nombre del restaurante, el perfil activo y la salida.
class RestaurantHomeAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  const RestaurantHomeAppBar({
    super.key,
    required this.role,
    required this.onSignOut,
  });

  final UserRole role;
  final VoidCallback onSignOut;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) => AppBar(
    title: Text(
      'La Llave',
      // Ajusta AppSizer.sp(18) para redistribuir el tamaño del título.
      style: TextStyle(
        fontFamily: AppFonts.montserrat,
        fontWeight: FontWeight.bold,
        fontSize: AppSizer.sp(18),
      ),
    ),
    actions: [
      Chip(
        avatar: Icon(roleIcon(role), size: AppSizer.sp(18)),
        label: Text(role.label),
        backgroundColor: Colors.white,
        side: BorderSide.none,
      ),
      SizedBox(width: AppSizer.w(8)),
      IconButton(
        tooltip: 'Cambiar perfil',
        onPressed: onSignOut,
        icon: const Icon(Icons.logout),
      ),
      SizedBox(width: AppSizer.w(8)),
    ],
  );
}
