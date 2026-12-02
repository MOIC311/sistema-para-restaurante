import 'package:flutter/material.dart';

import '../controllers/restaurant_controller.dart';
import '../shared/app_sizer.dart';
import 'inventory/add_inventory_product_dialog.dart';
import 'inventory/inventory_alert_card.dart';
import 'inventory/inventory_stock_list.dart';

/// Compone las alertas de stock y la lista actual del inventario.
class InventoryScreen extends StatelessWidget {
  const InventoryScreen({super.key, required this.controller});

  final RestaurantController controller;

  @override
  Widget build(BuildContext context) {
    final lowStock =
        controller.inventory.where((item) => item.isLow).length +
        controller.productStocks.where((item) => item.isLow).length;
    return ListView(
      padding: EdgeInsets.all(AppSizer.w(20).clamp(20, 32).toDouble()),
      children: [
        Text('Inventario', style: Theme.of(context).textTheme.headlineMedium),
        SizedBox(height: AppSizer.h(4)),
        const Text(
          'Registra las existencias reales de cocina y barra. Los consumos '
          'configurados en las recetas se descuentan al enviar pedidos.',
        ),
        SizedBox(height: AppSizer.h(18)),
        InventoryAlertCard(lowStockCount: lowStock),
        SizedBox(height: AppSizer.h(12)),
        if (controller.canManageProductStock)
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.icon(
              key: const Key('add-inventory-resource'),
              onPressed: () => _addResource(context),
              icon: const Icon(Icons.add),
              label: const Text('Agregar recurso'),
            ),
          ),
        SizedBox(height: AppSizer.h(12)),
        InventoryStockList(
          items: controller.inventory,
          canAdjust: controller.canManageProductStock,
          onAdjust: controller.adjustInventoryStock,
        ),
      ],
    );
  }

  Future<void> _addResource(BuildContext context) async {
    final draft =
        await showDialog<
          ({String name, String unit, double quantity, double minimum})
        >(context: context, builder: (_) => const AddInventoryProductDialog());
    if (draft == null || !context.mounted) return;
    try {
      controller.addInventoryProduct(
        name: draft.name,
        unit: draft.unit,
        quantity: draft.quantity,
        minimum: draft.minimum,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Recurso agregado al inventario.')),
      );
    } on ArgumentError catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.message?.toString() ?? 'Datos inválidos.'),
        ),
      );
    }
  }
}
