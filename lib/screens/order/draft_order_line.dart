import 'package:flutter/material.dart';

import '../../models/restaurant_models.dart';
import '../../shared/app_sizer.dart';
import '../../shared/formatters.dart';

/// Muestra un producto del borrador y sus controles de cantidad y nota.
class DraftOrderLine extends StatelessWidget {
  const DraftOrderLine({
    super.key,
    required this.line,
    required this.onDecrease,
    required this.onIncrease,
    required this.onNote,
  });

  final OrderDraftItem line;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;
  final VoidCallback onNote;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              line.product.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              // Ajusta AppSizer.sp(14) para redistribuir el nombre del producto.
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: AppSizer.sp(14),
              ),
            ),
            Text(
              '${line.product.area.label} · ${formatCurrency(line.product.price * line.quantity)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            TextButton.icon(
              onPressed: onNote,
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
              ),
              icon: Icon(Icons.edit_note, size: AppSizer.sp(17)),
              label: Text(
                line.note.isEmpty ? 'Agregar nota' : line.note,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
      IconButton(
        tooltip: 'Quitar uno',
        visualDensity: VisualDensity.compact,
        onPressed: onDecrease,
        icon: const Icon(Icons.remove_circle_outline),
      ),
      Text(
        '${line.quantity}',
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      IconButton(
        tooltip: 'Agregar uno',
        visualDensity: VisualDensity.compact,
        onPressed: onIncrease,
        icon: const Icon(Icons.add_circle_outline),
      ),
    ],
  );
}
