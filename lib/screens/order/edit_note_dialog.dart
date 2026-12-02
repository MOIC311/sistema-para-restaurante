import 'package:flutter/material.dart';

/// Permite editar la nota opcional de un producto del borrador.
class EditNoteDialog extends StatefulWidget {
  const EditNoteDialog({
    super.key,
    required this.initialNote,
    required this.productName,
  });

  final String initialNote;
  final String productName;

  @override
  State<EditNoteDialog> createState() => _EditNoteDialogState();
}

class _EditNoteDialogState extends State<EditNoteDialog> {
  late final TextEditingController _textController = TextEditingController(
    text: widget.initialNote,
  );

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('Observaciones · ${widget.productName}'),
    content: TextField(
      controller: _textController,
      autofocus: true,
      maxLength: 100,
      decoration: const InputDecoration(
        hintText: 'Ej. sin cebolla, poco hielo',
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, _textController.text),
        // Ajusta el estilo global para redistribuir el texto de los botones.
        child: const Text('Guardar'),
      ),
    ],
  );
}
