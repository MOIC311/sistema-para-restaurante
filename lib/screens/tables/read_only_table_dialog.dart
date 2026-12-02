import 'package:flutter/material.dart';

import '../../models/restaurant_models.dart';
import '../../shared/app_sizer.dart';

/// Muestra las comandas cuando el perfil solo puede consultar una mesa.
class ReadOnlyTableDialog extends StatelessWidget {
  const ReadOnlyTableDialog({
    super.key,
    required this.table,
    required this.status,
    required this.tickets,
  });

  final RestaurantTable table;
  final TableStatus status;
  final List<Ticket> tickets;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(
      'Mesa ${table.id.toString().padLeft(2, '0')} · ${status.label}',
    ),
    content: tickets.isEmpty
        ? const Text('No hay comandas registradas en esta sesión.')
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: tickets
                .map(
                  (ticket) => Padding(
                    padding: EdgeInsets.only(bottom: AppSizer.h(8)),
                    child: Text(
                      'Comanda #${ticket.number} · ${ticket.items.length} productos',
                    ),
                  ),
                )
                .toList(),
          ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cerrar'),
      ),
    ],
  );
}
