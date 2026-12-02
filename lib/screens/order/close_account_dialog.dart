import 'package:flutter/material.dart';

/// Pide confirmar el cierre de la cuenta actual.
class CloseAccountDialog extends StatelessWidget {
  const CloseAccountDialog({super.key});

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('¿Continuar al cobro?'),
    content: const Text(
      'Revisa el total y registra el método de pago antes de liberar la mesa.',
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context, false),
        child: const Text('Cancelar'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, true),
        child: const Text('Continuar'),
      ),
    ],
  );
}
