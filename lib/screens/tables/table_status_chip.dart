import 'package:flutter/material.dart';

import '../../models/restaurant_models.dart';
import '../../shared/app_sizer.dart';
import 'table_status_presentation.dart';

/// Muestra un estado de mesa con su icono y color correspondientes.
class TableStatusChip extends StatelessWidget {
  const TableStatusChip({super.key, required this.status, required this.color});

  final TableStatus status;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      // Ajusta AppSizer.sp(15) para redistribuir el icono del estado.
      Icon(tableStatusIcon(status), size: AppSizer.sp(15), color: color),
      SizedBox(width: AppSizer.w(4)),
      Text(
        status.label,
        // Ajusta AppSizer.sp(13) para redistribuir el tamaño de la etiqueta.
        style: TextStyle(
          color: color,
          fontSize: AppSizer.sp(13),
          fontWeight: FontWeight.w700,
        ),
      ),
    ],
  );
}
