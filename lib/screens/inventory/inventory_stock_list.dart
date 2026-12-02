import 'package:flutter/material.dart';

import '../../models/restaurant_models.dart';
import '../../shared/app_colors.dart';
import '../../shared/app_fonts.dart';
import '../../shared/app_sizer.dart';
import 'stock_count_field.dart';

/// Construye las filas a partir de la lista actual del controlador.
class InventoryStockList extends StatelessWidget {
  const InventoryStockList({
    super.key,
    required this.items,
    required this.canAdjust,
    required this.onAdjust,
  });

  final List<InventoryProduct> items;
  final bool canAdjust;
  final void Function(String name, double change) onAdjust;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        ListTile(
          title: Text(
            'Existencias',
            style: TextStyle(
              fontFamily: AppFonts.montserrat,
              fontWeight: FontWeight.bold,
              fontSize: AppSizer.sp(14),
            ),
          ),
          trailing: const Text('Disponible / mínimo'),
        ),
        const Divider(height: 1),
        if (items.isEmpty)
          const ListTile(
            title: Text('No hay recursos registrados.'),
            subtitle: Text('Agrega las existencias reales para comenzar.'),
          ),
        ...items.map(
          (item) => Column(
            children: [
              ListTile(
                leading: Icon(
                  item.isLow
                      ? Icons.warning_amber_rounded
                      : Icons.check_circle_outline,
                  // Cambia este icono/color para distinguir visualmente el estado.
                  color: item.isLow ? AppColors.warning : AppColors.success,
                ),
                title: Text(item.name),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${item.quantity} ${item.unit} / ${item.minimum} ${item.unit}',
                    ),
                    Text(item.isLow ? 'Stock bajo' : 'Existencia normal'),
                  ],
                ),
                trailing: canAdjust
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            key: ValueKey('inventory-decrease-${item.name}'),
                            tooltip: 'Restar una unidad',
                            onPressed: item.quantity < 1
                                ? null
                                : () => onAdjust(item.name, -1),
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          IconButton(
                            key: ValueKey('inventory-increase-${item.name}'),
                            tooltip: 'Agregar una unidad',
                            onPressed: () => onAdjust(item.name, 1),
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                        ],
                      )
                    : null,
              ),
              if (canAdjust)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: StockCountField(
                    itemId: item.name,
                    quantity: item.quantity,
                    unit: item.unit,
                    allowDecimals: true,
                    onSave: (quantity) =>
                        onAdjust(item.name, quantity - item.quantity),
                  ),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}
