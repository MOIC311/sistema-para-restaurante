import 'package:flutter/material.dart';

import '../../shared/app_sizer.dart';

/// Muestra el estado vacío cuando no hay comandas pendientes.
class EmptyPreparationCard extends StatelessWidget {
  const EmptyPreparationCard({super.key});

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      // Ajusta el padding para redistribuir el espacio del estado vacío.
      padding: EdgeInsets.all(AppSizer.w(28)),
      child: const Center(child: Text('No hay comandas pendientes.')),
    ),
  );
}
