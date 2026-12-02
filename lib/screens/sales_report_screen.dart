import 'package:flutter/material.dart';

import '../controllers/restaurant_controller.dart';
import '../models/restaurant_models.dart';
import '../shared/app_sizer.dart';
import '../shared/formatters.dart';

class SalesReportScreen extends StatelessWidget {
  const SalesReportScreen({super.key, required this.controller});

  final RestaurantController controller;

  @override
  Widget build(BuildContext context) {
    final sold = controller.soldProductsToday;
    final salesByMethod = controller.salesByMethodToday;
    final now = DateTime.now();
    return ListView(
      padding: EdgeInsets.all(AppSizer.w(20).clamp(20, 32).toDouble()),
      children: [
        Text(
          'Ventas del día',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        SizedBox(height: AppSizer.h(4)),
        Text(
          '${now.day.toString().padLeft(2, '0')}/'
          '${now.month.toString().padLeft(2, '0')}/${now.year}',
        ),
        SizedBox(height: AppSizer.h(16)),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total cobrado',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  formatCurrency(controller.salesToday),
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const Divider(height: 24),
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    for (final method in [
                      PaymentMethod.cash,
                      PaymentMethod.transfer,
                      PaymentMethod.card,
                    ])
                      Text(
                        '${method.label}: '
                        '${formatCurrency(salesByMethod[method] ?? 0)}',
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: AppSizer.h(16)),
        Text(
          'Productos vendidos y existencia',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const Padding(
          padding: EdgeInsets.only(top: 6, bottom: 10),
          child: Text(
            'La existencia restante se estima con las recetas capturadas y el '
            'inventario actual. Los productos sin receta aparecen pendientes.',
          ),
        ),
        Card(
          clipBehavior: Clip.antiAlias,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text('Producto')),
                DataColumn(label: Text('Vendidos'), numeric: true),
                DataColumn(label: Text('Restantes*'), numeric: true),
              ],
              rows: controller.products
                  .map(
                    (product) => DataRow(
                      cells: [
                        DataCell(Text(product.name)),
                        DataCell(Text('${sold[product.id] ?? 0}')),
                        DataCell(
                          Text(
                            controller
                                    .remainingServingsFor(product)
                                    ?.toString() ??
                                'Sin receta',
                          ),
                        ),
                      ],
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.only(top: 8),
          child: Text(
            '* Porciones estimadas según receta e inventario actual.',
          ),
        ),
      ],
    );
  }
}
