import 'package:flutter/material.dart';

import '../shared/app_sizer.dart';

/// Muestra al usuario el error que impidió iniciar la aplicación.
class StartupErrorScreen extends StatelessWidget {
  const StartupErrorScreen({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Padding(
        padding: EdgeInsets.all(AppSizer.w(24).clamp(24, 40).toDouble()),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Ajusta AppSizer.sp(48) para redistribuir el icono del error.
            Icon(Icons.error_outline, size: AppSizer.sp(48), color: Colors.red),
            SizedBox(height: AppSizer.h(12)),
            const Text('No se pudieron cargar los datos iniciales.'),
            SizedBox(height: AppSizer.h(8)),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    ),
  );
}
