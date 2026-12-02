import 'package:flutter/material.dart';

import '../../models/restaurant_models.dart';
import '../../shared/app_colors.dart';
import '../../shared/app_sizer.dart';
import '../../shared/app_text_styles.dart';
import '../../shared/formatters.dart';

/// Confirma el pago o cierre sin saldo y ofrece volver a la lista de mesas.
class PaymentSuccessPanel extends StatelessWidget {
  const PaymentSuccessPanel({
    super.key,
    required this.table,
    required this.total,
    required this.allocations,
    required this.closedWithoutCharge,
    required this.onReturnToTables,
  });

  final RestaurantTable table;
  final double total;
  final List<PaymentAllocation> allocations;
  final bool closedWithoutCharge;
  final VoidCallback onReturnToTables;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: EdgeInsets.all(AppSizer.w(24).clamp(24, 36).toDouble()),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(AppSizer.w(28).clamp(28, 40).toDouble()),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.check_circle_outline,
                  size: AppSizer.sp(64),
                  color: AppColors.success,
                ),
                SizedBox(height: AppSizer.h(16)),
                Text(
                  closedWithoutCharge ? 'Mesa liberada' : 'Pago acreditado',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.txtStyle24w600,
                ),
                SizedBox(height: AppSizer.h(8)),
                Text(
                  'Mesa ${table.id.toString().padLeft(2, '0')}',
                  style: AppTextStyles.txtStyle18w600,
                ),
                if (closedWithoutCharge)
                  Padding(
                    padding: EdgeInsets.only(top: AppSizer.h(8)),
                    child: Text(
                      'La cuenta no tenía saldo pendiente.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.txtStyle14w401,
                    ),
                  )
                else ...[
                  SizedBox(height: AppSizer.h(8)),
                  Text(
                    formatCurrency(total),
                    style: AppTextStyles.txtStyle24w600.copyWith(
                      color: AppColors.orange,
                    ),
                  ),
                  for (final allocation in allocations)
                    Padding(
                      padding: EdgeInsets.only(top: AppSizer.h(4)),
                      child: Text(
                        '${allocation.method.label}: ${formatCurrency(allocation.amount)}',
                        style: AppTextStyles.txtStyle14w401,
                      ),
                    ),
                ],
                SizedBox(height: AppSizer.h(24)),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: onReturnToTables,
                    icon: const Icon(Icons.table_bar_outlined),
                    label: const Text('Volver a mesas'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
