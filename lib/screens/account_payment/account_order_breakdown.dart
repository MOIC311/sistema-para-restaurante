import 'package:flutter/material.dart';

import '../../models/restaurant_models.dart';
import '../../shared/app_colors.dart';
import '../../shared/app_sizer.dart';
import '../../shared/app_text_styles.dart';
import '../../shared/formatters.dart';

/// Resume en una sola lista los productos de todas las comandas de una mesa.
class AccountOrderBreakdown extends StatelessWidget {
  const AccountOrderBreakdown({
    super.key,
    required this.tickets,
    required this.total,
  });

  final List<Ticket> tickets;
  final double total;

  @override
  Widget build(BuildContext context) {
    final lines = <String, _AccountLine>{};
    for (final ticket in tickets) {
      for (final item in ticket.items) {
        final key = '${item.productId}:${item.price.toStringAsFixed(2)}';
        final line = lines.putIfAbsent(
          key,
          () => _AccountLine(name: item.name, unitPrice: item.price),
        );
        line.quantity += item.quantity;
      }
    }

    return Card(
      child: Padding(
        padding: EdgeInsets.all(AppSizer.w(18).clamp(18, 26).toDouble()),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Desglose del pedido',
                    style: AppTextStyles.txtStyle20w600,
                  ),
                ),
                Text(
                  '${tickets.length} comandas',
                  style: AppTextStyles.txtStyle14w401,
                ),
              ],
            ),
            Divider(height: AppSizer.h(20)),
            if (lines.isEmpty)
              const Text('Esta cuenta no tiene productos pendientes.')
            else
              for (final line in lines.values) ...[
                Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSizer.h(6)),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              line.name,
                              style: AppTextStyles.txtStyle16w600,
                            ),
                            Text(
                              '${line.quantity} × ${formatCurrency(line.unitPrice)}',
                              style: AppTextStyles.txtStyle14w401,
                            ),
                          ],
                        ),
                      ),
                      Text(
                        formatCurrency(line.total),
                        style: AppTextStyles.txtStyle16w600,
                      ),
                    ],
                  ),
                ),
              ],
            Divider(height: AppSizer.h(20)),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Total a pagar',
                    style: AppTextStyles.txtStyle18w600,
                  ),
                ),
                Text(
                  formatCurrency(total),
                  style: AppTextStyles.txtStyle20w600.copyWith(
                    color: AppColors.orange,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountLine {
  _AccountLine({required this.name, required this.unitPrice});

  final String name;
  final double unitPrice;
  int quantity = 0;

  double get total => quantity * unitPrice;
}
