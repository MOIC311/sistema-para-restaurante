import 'package:flutter/material.dart';

/// Pide confirmar la eliminación de un producto de la carta.
class DeleteMenuProductDialog extends StatelessWidget {
  const DeleteMenuProductDialog({super.key, required this.productName});

  final String productName;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Eliminar producto'),
    content: Text('¿Quieres quitar "$productName" de la carta?'),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context, false),
        child: const Text('Cancelar'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, true),
        child: const Text('Eliminar'),
      ),
    ],
  );
}
