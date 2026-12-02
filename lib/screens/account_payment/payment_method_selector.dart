import 'package:flutter/material.dart';

import '../../models/restaurant_models.dart';
import '../../shared/app_sizer.dart';

/// Permite elegir un solo método de pago o una distribución mixta.
class PaymentMethodSelector extends StatelessWidget {
  const PaymentMethodSelector({
    super.key,
    required this.selectedMethod,
    required this.onSelected,
  });

  final PaymentMethod selectedMethod;
  final ValueChanged<PaymentMethod> onSelected;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSizer.w(8),
    runSpacing: AppSizer.h(8),
    children: PaymentMethod.values
        .map(
          (method) => ChoiceChip(
            label: Text(method.label),
            selected: selectedMethod == method,
            onSelected: (_) => onSelected(method),
          ),
        )
        .toList(),
  );
}
