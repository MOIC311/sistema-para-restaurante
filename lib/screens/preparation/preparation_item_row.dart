import 'package:flutter/material.dart';

import '../../models/restaurant_models.dart';
import '../../shared/app_sizer.dart';
import 'item_status_action.dart';

/// Muestra un producto de la comanda junto con su acción de estado.
class PreparationItemRow extends StatelessWidget {
  const PreparationItemRow({
    super.key,
    required this.item,
    required this.onStatusChanged,
  });

  final TicketItem item;
  final ValueChanged<ItemStatus> onStatusChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: AppSizer.h(10)),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Ajusta el ancho reservado para el contador de productos.
        SizedBox(
          width: AppSizer.w(38).clamp(38, 48).toDouble(),
          child: Text(
            '${item.quantity}×',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.name,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              if (item.note.isNotEmpty)
                Text(item.note, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
        ItemStatusAction(item: item, onChanged: onStatusChanged),
      ],
    ),
  );
}
