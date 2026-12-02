import 'package:flutter/material.dart';

import '../controllers/restaurant_controller.dart';
import '../models/restaurant_models.dart';
import '../shared/app_sizer.dart';
import 'tables/read_only_table_dialog.dart';
import 'tables/restaurant_table_card.dart';
import 'tables/table_legend.dart';

/// Compone la leyenda de estados y las tarjetas de mesa del perfil actual.
class TablesScreen extends StatelessWidget {
  const TablesScreen({
    super.key,
    required this.controller,
    required this.canEditOrders,
    required this.onSelectTable,
  });

  final RestaurantController controller;
  final bool canEditOrders;
  final ValueChanged<RestaurantTable> onSelectTable;

  @override
  Widget build(BuildContext context) {
    final tables = controller.tables;
    return Padding(
      padding: EdgeInsets.all(AppSizer.w(20).clamp(20, 32).toDouble()),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Mesas', style: Theme.of(context).textTheme.headlineMedium),
          SizedBox(height: AppSizer.h(4)),
          Text(
            canEditOrders
                ? 'Selecciona una mesa para abrir o continuar una cuenta.'
                : 'Vista de consulta: los pedidos originales no se pueden editar.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          SizedBox(height: AppSizer.h(16)),
          const TableLegend(),
          SizedBox(height: AppSizer.h(16)),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) => GridView.builder(
                itemCount: tables.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: constraints.maxWidth < 560 ? 1 : 2,
                  mainAxisSpacing: AppSizer.h(12),
                  crossAxisSpacing: AppSizer.w(12),
                  childAspectRatio: constraints.maxWidth > 900
                      ? 3.6
                      : constraints.maxWidth < 560
                      ? 2.5
                      : 2.4,
                ),
                itemBuilder: (context, index) {
                  final table = tables[index];
                  return RestaurantTableCard(
                    table: table,
                    status: controller.statusFor(table),
                    tickets: controller.ticketsForTable(table.id),
                    billRequested: controller.isBillRequested(table.id),
                    onTap: canEditOrders
                        ? () => onSelectTable(table)
                        : () => _showReadOnly(context, table),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showReadOnly(BuildContext context, RestaurantTable table) {
    final status = controller.statusFor(table);
    final tickets = controller.ticketsForTable(table.id);
    showDialog<void>(
      context: context,
      builder: (context) =>
          ReadOnlyTableDialog(table: table, status: status, tickets: tickets),
    );
  }
}
