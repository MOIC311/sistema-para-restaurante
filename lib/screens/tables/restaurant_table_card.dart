import 'package:flutter/material.dart';

import '../../models/restaurant_models.dart';
import '../../shared/app_fonts.dart';
import '../../shared/app_sizer.dart';
import '../../shared/formatters.dart';
import 'table_status_chip.dart';
import 'table_status_presentation.dart';

/// Muestra el estado, las comandas y el total actual de una mesa.
class RestaurantTableCard extends StatelessWidget {
  const RestaurantTableCard({
    super.key,
    required this.table,
    required this.status,
    required this.tickets,
    required this.billRequested,
    required this.onTap,
  });

  final RestaurantTable table;
  final TableStatus status;
  final List<Ticket> tickets;
  final bool billRequested;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final displayStatus = billRequested ? TableStatus.billRequested : status;
    final color = tableStatusColor(displayStatus);
    final activeItems = tickets
        .expand((ticket) => ticket.items)
        .where(
          (item) =>
              item.status == ItemStatus.pending ||
              item.status == ItemStatus.preparing,
        )
        .length;
    final total = tickets.fold<double>(0, (sum, ticket) => sum + ticket.total);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          // Ajusta el padding para redistribuir el contenido de cada mesa.
          padding: EdgeInsets.symmetric(
            horizontal: AppSizer.w(14).clamp(14, 20).toDouble(),
            vertical: AppSizer.h(10),
          ),
          child: Row(
            children: [
              Container(
                // Cambia estos valores para redistribuir el contenedor del icono.
                width: AppSizer.w(42).clamp(42, 52).toDouble(),
                height: AppSizer.h(42),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(
                    AppSizer.w(13).clamp(13, 18).toDouble(),
                  ),
                ),
                child: Icon(Icons.table_bar_rounded, color: color),
              ),
              SizedBox(width: AppSizer.w(12).clamp(12, 18).toDouble()),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Mesa ${table.id.toString().padLeft(2, '0')}',
                      // Ajusta AppSizer.sp(18) para redistribuir este título.
                      style: TextStyle(
                        fontFamily: AppFonts.montserrat,
                        fontWeight: FontWeight.bold,
                        fontSize: AppSizer.sp(18),
                      ),
                    ),
                    SizedBox(height: AppSizer.h(3)),
                    Text(
                      tickets.isEmpty
                          ? (table.server ?? 'Sin cuenta')
                          : '$activeItems pendientes · ${tickets.length} comandas',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              SizedBox(width: AppSizer.w(8).clamp(8, 12).toDouble()),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  TableStatusChip(status: displayStatus, color: color),
                  if (tickets.isNotEmpty) ...[
                    SizedBox(height: AppSizer.h(4)),
                    Text(
                      formatCurrency(total),
                      style: TextStyle(
                        fontSize: AppSizer.sp(14),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
