import 'package:flutter/material.dart';

import '../../models/restaurant_models.dart';
import '../../shared/app_colors.dart';
import '../../shared/app_sizer.dart';
import '../../shared/formatters.dart';
import 'preparation_area_summary.dart';

/// Confirma el envío y agrupa los productos por área de preparación.
class TicketConfirmationDialog extends StatelessWidget {
  const TicketConfirmationDialog({super.key, required this.ticket});

  final Ticket ticket;

  @override
  Widget build(BuildContext context) {
    final kitchen = ticket.items
        .where((item) => item.area == PreparationArea.kitchen)
        .toList();
    final bar = ticket.items
        .where((item) => item.area == PreparationArea.bar)
        .toList();
    return AlertDialog(
      // Ajusta AppSizer.sp(50) para redistribuir el icono de confirmación.
      icon: Icon(
        Icons.check_circle,
        color: AppColors.success,
        size: AppSizer.sp(50),
      ),
      title: const Text('Comanda enviada'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Comanda #${ticket.number} · Mesa ${ticket.tableId.toString().padLeft(2, '0')}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: AppSizer.h(14)),
            if (kitchen.isNotEmpty)
              PreparationAreaSummary(
                area: PreparationArea.kitchen,
                items: kitchen,
              ),
            if (bar.isNotEmpty)
              PreparationAreaSummary(area: PreparationArea.bar, items: bar),
            SizedBox(height: AppSizer.h(8)),
            Text('Total: ${formatCurrency(ticket.total)}'),
          ],
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Aceptar'),
        ),
      ],
    );
  }
}
