import 'package:flutter/material.dart';

import '../../models/restaurant_models.dart';
import '../../shared/app_sizer.dart';
import 'table_status_presentation.dart';

/// Asocia cada estado de mesa con su color y etiqueta.
class TableLegend extends StatelessWidget {
  const TableLegend({super.key});

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSizer.w(16),
    runSpacing: AppSizer.h(8),
    children: TableStatus.values
        .map(
          (status) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                // Cambia estos dos valores para redistribuir el marcador de color.
                width: AppSizer.w(9),
                height: AppSizer.h(9),
                decoration: BoxDecoration(
                  color: tableStatusColor(status),
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(width: AppSizer.w(6)),
              Text(status.label, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        )
        .toList(),
  );
}
