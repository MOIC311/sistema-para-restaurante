import 'package:flutter/material.dart';

import '../../models/restaurant_models.dart';
import '../../shared/app_sizer.dart';
import '../../shared/formatters.dart';
import 'preparation_item_row.dart';

/// Agrupa los productos pendientes y los datos de una comanda.
class PreparationTicketCard extends StatelessWidget {
  const PreparationTicketCard({
    super.key,
    required this.ticket,
    required this.area,
    required this.onStatusChanged,
  });

  final Ticket ticket;
  final PreparationArea area;
  final void Function(TicketItem item, ItemStatus status) onStatusChanged;

  @override
  Widget build(BuildContext context) {
    final items = ticket.items
        .where(
          (item) => item.area == area && item.status != ItemStatus.delivered,
        )
        .toList();
    if (items.isEmpty) return const SizedBox.shrink();

    return Card(
      margin: EdgeInsets.only(bottom: AppSizer.h(12)),
      child: Padding(
        // Ajusta el padding para redistribuir el espacio de cada comanda.
        padding: EdgeInsets.all(AppSizer.w(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Comanda #${ticket.number} · Mesa ${ticket.tableId.toString().padLeft(2, '0')}',
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                Text(
                  formatElapsed(ticket.createdAt),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            SizedBox(height: AppSizer.h(4)),
            Text(
              'Mesero: ${ticket.waiter}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            Divider(height: AppSizer.h(24)),
            ...items.map(
              (item) => PreparationItemRow(
                item: item,
                onStatusChanged: (status) => onStatusChanged(item, status),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
