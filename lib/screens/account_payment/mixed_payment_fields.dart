import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/restaurant_models.dart';
import '../../shared/app_sizer.dart';
import '../../shared/app_text_styles.dart';
import '../../shared/formatters.dart';

/// Captura cuánto se recibirá en efectivo, tarjeta y transferencia.
class MixedPaymentFields extends StatelessWidget {
  const MixedPaymentFields({
    super.key,
    required this.total,
    required this.amounts,
    required this.onChanged,
  });

  static const methods = [
    PaymentMethod.cash,
    PaymentMethod.card,
    PaymentMethod.transfer,
  ];

  final double total;
  final Map<PaymentMethod, String> amounts;
  final void Function(PaymentMethod method, String value) onChanged;

  @override
  Widget build(BuildContext context) {
    final entered = methods.fold<double>(
      0,
      (sum, method) => sum + (double.tryParse(amounts[method] ?? '') ?? 0),
    );
    final difference = total - entered;
    final status = difference.abs() < 0.01
        ? 'Distribución completa'
        : difference > 0
        ? 'Faltan ${formatCurrency(difference)}'
        : 'Excede el total por ${formatCurrency(-difference)}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Distribuye el total entre al menos dos métodos.',
          style: AppTextStyles.txtStyle14w401,
        ),
        SizedBox(height: AppSizer.h(10)),
        for (final method in methods) ...[
          TextFormField(
            key: ValueKey('mixed-payment-${method.name}'),
            initialValue: amounts[method],
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
            ],
            decoration: InputDecoration(
              labelText: method.label,
              prefixText: '\$ ',
            ),
            onChanged: (value) => onChanged(method, value),
          ),
          SizedBox(height: AppSizer.h(8)),
        ],
        Text(status, style: AppTextStyles.txtStyle14w600),
      ],
    );
  }
}
