import 'package:flutter/material.dart';

class AddInventoryProductDialog extends StatefulWidget {
  const AddInventoryProductDialog({super.key});

  @override
  State<AddInventoryProductDialog> createState() =>
      _AddInventoryProductDialogState();
}

class _AddInventoryProductDialogState extends State<AddInventoryProductDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _quantityController = TextEditingController(text: '0');
  final _minimumController = TextEditingController(text: '0');
  String _unit = 'g';

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _minimumController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, (
      name: _nameController.text.trim(),
      unit: _unit,
      quantity: double.parse(_quantityController.text.trim()),
      minimum: double.parse(_minimumController.text.trim()),
    ));
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Agregar recurso'),
    content: Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            key: const Key('inventory-name'),
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Ingrediente'),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Escribe el nombre del ingrediente.'
                : null,
          ),
          DropdownButtonFormField<String>(
            initialValue: _unit,
            decoration: const InputDecoration(labelText: 'Unidad'),
            items: const ['g', 'kg', 'ml', 'l']
                .map((unit) => DropdownMenuItem(value: unit, child: Text(unit)))
                .toList(),
            onChanged: (value) {
              if (value != null) setState(() => _unit = value);
            },
          ),
          TextFormField(
            key: const Key('inventory-quantity'),
            controller: _quantityController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Cantidad disponible'),
            validator: _validateAmount,
          ),
          TextFormField(
            key: const Key('inventory-minimum'),
            controller: _minimumController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Mínimo de alerta'),
            validator: _validateAmount,
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton(onPressed: _save, child: const Text('Agregar')),
    ],
  );

  String? _validateAmount(String? value) {
    final amount = double.tryParse(value?.trim() ?? '');
    return amount == null || !amount.isFinite || amount < 0
        ? 'Escribe una cantidad de cero o más.'
        : null;
  }
}
