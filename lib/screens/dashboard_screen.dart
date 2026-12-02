import 'package:flutter/material.dart';

import '../controllers/restaurant_controller.dart';
import '../models/restaurant_models.dart';
import '../shared/app_colors.dart';
import '../shared/app_sizer.dart';
import '../shared/app_text_styles.dart';
import '../shared/formatters.dart';
import 'dashboard/metric_card.dart';
import 'dashboard/module_chip.dart';

/// Compone las métricas operativas y los módulos de referencia del administrador.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.controller,
    required this.onOpenProducts,
    required this.onOpenReports,
  });

  final RestaurantController controller;
  final VoidCallback onOpenProducts;
  final VoidCallback onOpenReports;

  @override
  Widget build(BuildContext context) {
    final occupied = controller.tables
        .where((table) => controller.statusFor(table) != TableStatus.free)
        .length;
    final tickets = controller.tickets;
    final pending = tickets
        .expand((ticket) => ticket.items)
        .where(
          (item) =>
              item.status == ItemStatus.pending ||
              item.status == ItemStatus.preparing,
        )
        .length;
    final sales = controller.salesToday;
    return ListView(
      padding: EdgeInsets.all(AppSizer.w(20).clamp(20, 32).toDouble()),
      children: [
        Text(
          'Panel de operación',
          style: AppTextStyles.txtStyle28w600.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: AppSizer.h(4)),
        Text(
          'Resumen de la operación y ventas cobradas hoy.',
          style: AppTextStyles.txtStyle16w401,
        ),
        SizedBox(height: AppSizer.h(16)),
        Card(
          child: Padding(
            padding: EdgeInsets.all(AppSizer.w(18).clamp(18, 28).toDouble()),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Módulos administrativos',
                  style: AppTextStyles.txtStyle20w600.copyWith(
                    color: AppColors.orange,
                  ),
                ),
                SizedBox(height: AppSizer.h(12)),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ModuleChip(
                      icon: Icons.fastfood_outlined,
                      label: 'Productos',
                      onTap: onOpenProducts,
                    ),
                    const ModuleChip(
                      icon: Icons.category_outlined,
                      label: 'Categorías',
                    ),
                    const ModuleChip(
                      icon: Icons.menu_book_outlined,
                      label: 'Recetas',
                    ),
                    const ModuleChip(
                      icon: Icons.people_outline,
                      label: 'Usuarios',
                    ),
                    ModuleChip(
                      icon: Icons.bar_chart_outlined,
                      label: 'Reportes',
                      onTap: onOpenReports,
                    ),
                    const ModuleChip(icon: Icons.tune, label: 'Configuración'),
                  ],
                ),
                SizedBox(height: AppSizer.h(10)),
                Text(
                  'Productos administra bebidas e inventario; Ventas muestra '
                  'cobros, métodos de pago y existencias estimadas por receta.',
                  style: AppTextStyles.txtStyle14w401,
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: AppSizer.h(20)),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth > 900 ? 4 : 2;
            final childAspectRatio = constraints.maxWidth < 560 ? 0.95 : 1.65;
            return GridView.count(
              crossAxisCount: columns,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: childAspectRatio,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                MetricCard(
                  label: 'Mesas activas',
                  value: '$occupied / ${controller.tables.length}',
                  icon: Icons.table_restaurant_outlined,
                  color: AppColors.blue,
                ),
                MetricCard(
                  label: 'Comandas',
                  value: '${tickets.length}',
                  icon: Icons.receipt_long_outlined,
                  color: AppColors.purple,
                ),
                MetricCard(
                  label: 'Productos pendientes',
                  value: '$pending',
                  icon: Icons.schedule,
                  color: AppColors.warning,
                ),
                MetricCard(
                  label: 'Cobrado hoy',
                  value: formatCurrency(sales),
                  icon: Icons.payments_outlined,
                  color: AppColors.success,
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
