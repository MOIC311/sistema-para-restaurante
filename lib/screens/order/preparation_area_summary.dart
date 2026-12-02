import 'package:flutter/material.dart';

import '../../models/restaurant_models.dart';
import '../../shared/app_sizer.dart';

/// Resume los productos de la comanda destinados a un área de preparación.
class PreparationAreaSummary extends StatelessWidget {
  const PreparationAreaSummary({
    super.key,
    required this.area,
    required this.items,
  });

  final PreparationArea area;
  final List<TicketItem> items;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: AppSizer.h(10)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(area.label, style: const TextStyle(fontWeight: FontWeight.bold)),
        ...items.map(
          (item) => Text(
            '${item.quantity} ${item.name}${item.note.isEmpty ? '' : ' · ${item.note}'}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    ),
  );
}
