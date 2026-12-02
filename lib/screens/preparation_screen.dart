import 'package:flutter/material.dart';

import '../controllers/restaurant_controller.dart';
import '../models/restaurant_models.dart';
import '../shared/app_sizer.dart';
import 'preparation/empty_preparation_card.dart';
import 'preparation/preparation_ticket_card.dart';

/// Lista las comandas del área y maneja los cambios de estado.
class PreparationScreen extends StatelessWidget {
  const PreparationScreen({
    super.key,
    required this.controller,
    required this.area,
  });

  final RestaurantController controller;
  final PreparationArea area;

  @override
  Widget build(BuildContext context) {
    final tickets = controller.ticketsForArea(area);
    return ListView(
      padding: EdgeInsets.all(AppSizer.w(20).clamp(20, 32).toDouble()),
      children: [
        Text(
          'Comandas de ${area.label.toLowerCase()}',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        SizedBox(height: AppSizer.h(4)),
        const Text('Actualiza el avance sin modificar el pedido original.'),
        SizedBox(height: AppSizer.h(18)),
        if (tickets.isEmpty)
          const EmptyPreparationCard()
        else
          ...tickets.map(
            (ticket) => PreparationTicketCard(
              ticket: ticket,
              area: area,
              onStatusChanged: (item, status) =>
                  controller.updateItemStatus(item.id, status),
            ),
          ),
      ],
    );
  }
}
