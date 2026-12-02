import 'package:flutter/material.dart';

import '../../models/restaurant_models.dart';
import '../../shared/app_sizer.dart';
import '../../shared/formatters.dart';
import 'draft_order_line.dart';

/// Muestra los productos del borrador, el total y las acciones del pedido.
class OrderSummaryPanel extends StatelessWidget {
  const OrderSummaryPanel({
    super.key,
    required this.items,
    required this.existingTickets,
    required this.total,
    required this.showCloseAccount,
    required this.onDecrease,
    required this.onIncrease,
    required this.onEditNote,
    required this.onSend,
    required this.onCloseAccount,
  });

  final List<OrderDraftItem> items;
  final List<Ticket> existingTickets;
  final double total;
  final bool showCloseAccount;
  final ValueChanged<OrderDraftItem> onDecrease;
  final ValueChanged<OrderDraftItem> onIncrease;
  final ValueChanged<OrderDraftItem> onEditNote;
  final VoidCallback onSend;
  final VoidCallback onCloseAccount;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: Padding(
      // Ajusta este padding para redistribuir el espacio del resumen.
      padding: EdgeInsets.all(AppSizer.w(14).clamp(14, 20).toDouble()),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Pedido en construcción',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              Text('${items.length} prod.'),
            ],
          ),
          if (existingTickets.isNotEmpty)
            Padding(
              padding: EdgeInsets.only(top: AppSizer.h(4)),
              child: Text(
                '${existingTickets.length} comandas enviadas · cuenta acumulada',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          Divider(height: AppSizer.h(18)),
          Expanded(
            child: items.isEmpty
                ? const Center(
                    child: Text(
                      'Agrega productos del catálogo.',
                      textAlign: TextAlign.center,
                    ),
                  )
                : ListView.separated(
                    itemCount: items.length,
                    separatorBuilder: (_, _) => Divider(height: AppSizer.h(12)),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return DraftOrderLine(
                        line: item,
                        onDecrease: () => onDecrease(item),
                        onIncrease: () => onIncrease(item),
                        onNote: () => onEditNote(item),
                      );
                    },
                  ),
          ),
          Divider(height: AppSizer.h(18)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Subtotal'),
              Text(
                formatCurrency(total),
                // Ajusta AppSizer.sp(18) para redistribuir la cifra total.
                style: TextStyle(
                  fontSize: AppSizer.sp(18),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: AppSizer.h(10)),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: items.isEmpty ? null : onSend,
              icon: const Icon(Icons.send_outlined),
              label: const Text('Enviar comanda'),
            ),
          ),
          if (showCloseAccount) ...[
            SizedBox(height: AppSizer.h(6)),
            SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                onPressed: onCloseAccount,
                icon: const Icon(Icons.task_alt),
                label: const Text('Cerrar cuenta y liberar mesa'),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}
