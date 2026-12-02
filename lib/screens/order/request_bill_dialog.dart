import 'package:flutter/material.dart';

import '../../shared/app_colors.dart';

/// Confirma que se solicitó la cuenta de la mesa.
class RequestBillDialog extends StatelessWidget {
  const RequestBillDialog({super.key});

  @override
  Widget build(BuildContext context) => AlertDialog(
    icon: const Icon(Icons.receipt_long, color: AppColors.warning),
    title: const Text('Cuenta solicitada'),
    content: const Text('Se marcó la mesa para iniciar el cobro simulado.'),
    actions: [
      FilledButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Aceptar'),
      ),
    ],
  );
}
