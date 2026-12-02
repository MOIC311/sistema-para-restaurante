import 'package:flutter/material.dart';

import '../../shared/app_sizer.dart';

/// Muestra la nota del prototipo debajo del selector de perfiles.
class WelcomeFooter extends StatelessWidget {
  const WelcomeFooter({super.key});

  @override
  Widget build(BuildContext context) => Text(
    'Prototipo funcional · Datos locales simulados',
    // Ajusta AppSizer.sp(12) para redistribuir el tamaño del texto secundario.
    style: TextStyle(color: Colors.white54, fontSize: AppSizer.sp(12)),
  );
}
