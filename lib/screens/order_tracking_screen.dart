import 'package:flutter/material.dart';

import '../controllers/restaurant_controller.dart';
import '../models/restaurant_models.dart';
import '../shared/app_sizer.dart';

class OrderTrackingScreen extends StatelessWidget {
  const OrderTrackingScreen({super.key, required this.controller});

  final RestaurantController controller;

  @override
  Widget build(BuildContext context) {
    final tickets = controller.activeTicketsForWaiter;
    return ListView(
      padding: EdgeInsets.all(AppSizer.w(20).clamp(20, 32).toDouble()),
      children: [
        Text(
          'Pedidos de clientes',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        SizedBox(height: AppSizer.h(4)),
        const Text('Consulta los productos y su estado de entrega.'),
        SizedBox(height: AppSizer.h(16)),
        if (tickets.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text('No hay pedidos abiertos.'),
            ),
          ),
        for (final ticket in tickets)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Comanda #${ticket.number} · Mesa '
                    '${ticket.tableId.toString().padLeft(2, '0')}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const Divider(),
                  for (final item in ticket.items)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('${item.quantity} × ${item.name}'),
                      subtitle: Text(
                        item.note.isEmpty ? item.area.label : item.note,
                      ),
                      trailing: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 4,
                        children: [
                          Chip(label: Text(_deliveryStatus(item.status))),
                          if (item.status == ItemStatus.ready)
                            IconButton(
                              key: ValueKey('deliver-${item.id}'),
                              tooltip: 'Marcar como entregado',
                              onPressed: () => controller.updateItemStatus(
                                item.id,
                                ItemStatus.delivered,
                              ),
                              icon: const Icon(Icons.check_circle_outline),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  String _deliveryStatus(ItemStatus status) => switch (status) {
    ItemStatus.pending || ItemStatus.preparing => 'En preparación',
    ItemStatus.ready => 'Listo',
    ItemStatus.delivered => 'Entregado',
  };
}
