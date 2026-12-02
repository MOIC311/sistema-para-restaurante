import 'package:flutter/material.dart';

import '../../models/restaurant_models.dart';

/// Muestra la acción para avanzar el estado de preparación de un producto.
class ItemStatusAction extends StatelessWidget {
  const ItemStatusAction({
    super.key,
    required this.item,
    required this.onChanged,
  });

  final TicketItem item;
  final ValueChanged<ItemStatus> onChanged;

  @override
  Widget build(BuildContext context) {
    final nextStatus = switch (item.status) {
      ItemStatus.pending => ItemStatus.preparing,
      ItemStatus.preparing => ItemStatus.ready,
      ItemStatus.ready => ItemStatus.ready,
      ItemStatus.delivered => ItemStatus.delivered,
    };
    final buttonLabel = switch (item.status) {
      ItemStatus.pending => 'Iniciar',
      ItemStatus.preparing => 'Marcar listo',
      ItemStatus.ready => 'Listo',
      ItemStatus.delivered => 'Entregado',
    };
    return OutlinedButton(
      onPressed: item.status == ItemStatus.ready
          ? null
          : () => onChanged(nextStatus),
      // Ajusta la tipografía desde AppTextStyles para cambiar el texto del botón.
      child: Text(buttonLabel),
    );
  }
}
