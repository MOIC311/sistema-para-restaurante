import 'package:flutter/material.dart';

import '../../shared/app_colors.dart';
import '../../shared/app_sizer.dart';
import '../../shared/app_text_styles.dart';

/// Muestra una etiqueta compacta para un módulo del panel.
class ModuleChip extends StatelessWidget {
  const ModuleChip({
    super.key,
    required this.icon,
    required this.label,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final avatar = Icon(icon, size: AppSizer.sp(17));
    final labelText = Text(label, style: AppTextStyles.txtStyle16w401);
    if (onTap == null) {
      return Chip(
        // Ajusta este tamaño si necesitas redistribuir los iconos del módulo.
        avatar: avatar,
        label: labelText,
        backgroundColor: AppColors.background,
        side: BorderSide.none,
      );
    }
    return ActionChip(
      avatar: avatar,
      label: labelText,
      onPressed: onTap,
      backgroundColor: AppColors.background,
      side: BorderSide.none,
    );
  }
}
