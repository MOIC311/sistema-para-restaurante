import 'package:flutter/material.dart';

import '../../shared/app_colors.dart';

/// Resume cuántos recursos del inventario están por debajo del mínimo.
class InventoryAlertCard extends StatelessWidget {
  const InventoryAlertCard({super.key, required this.lowStockCount});

  final int lowStockCount;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      leading: CircleAvatar(
        backgroundColor: AppColors.warning.withValues(alpha: 0.14),
        child: const Icon(
          Icons.warning_amber_rounded,
          color: AppColors.warning,
        ),
      ),
      title: Text('$lowStockCount alertas de stock bajo'),
      subtitle: const Text(
        'Los consumos configurados se descuentan al enviar pedidos.',
      ),
    ),
  );
}
