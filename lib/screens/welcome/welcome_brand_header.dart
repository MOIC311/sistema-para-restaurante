import 'package:flutter/material.dart';

import '../../shared/app_colors.dart';
import '../../shared/app_sizer.dart';
import '../../shared/app_text_styles.dart';

/// Muestra el símbolo, el nombre del restaurante y su descripción.
class WelcomeBrandHeader extends StatelessWidget {
  const WelcomeBrandHeader({super.key});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      // Ajusta este tamaño para redistribuir el icono principal de la marca.
      Icon(
        Icons.restaurant_menu_rounded,
        color: AppColors.orangeLight,
        size: AppSizer.w(76).clamp(76, 88).toDouble(),
      ),
      SizedBox(height: AppSizer.h(16)),
      Text(
        'LA LLAVE',
        style: AppTextStyles.txtStyle28w800.copyWith(
          color: Colors.white,
          letterSpacing: 2,
        ),
      ),
      SizedBox(height: AppSizer.h(10)),
      Text(
        'Sistema de operación para bar y restaurante',
        textAlign: TextAlign.center,
        style: AppTextStyles.txtStyle16w401.copyWith(color: Colors.white70),
      ),
    ],
  );
}
