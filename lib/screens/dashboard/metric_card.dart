import 'package:flutter/material.dart';

import '../../shared/app_colors.dart';
import '../../shared/app_sizer.dart';
import '../../shared/app_text_styles.dart';

/// Muestra una métrica operativa con icono, valor y etiqueta.
class MetricCard extends StatelessWidget {
  const MetricCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        // Ajusta este padding para redistribuir el espacio interior de la tarjeta.
        padding: EdgeInsets.all(AppSizer.w(16).clamp(16, 24).toDouble()),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Ajusta AppSizer.h(24) para cambiar el tamaño del icono.
            Icon(icon, color: color, size: AppSizer.h(24)),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.txtStyle24w700.copyWith(
                color: AppColors.ink,
              ),
            ),
            Text(label, style: AppTextStyles.txtStyle14w401),
          ],
        ),
      ),
    );
  }
}
