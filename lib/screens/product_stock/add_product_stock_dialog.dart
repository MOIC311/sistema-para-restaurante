import 'package:flutter/material.dart';

import '../../models/restaurant_models.dart';

class AddProductStockDialog extends StatefulWidget {
  const AddProductStockDialog({super.key});

  @override
  State<AddProductStockDialog> createState() => _AddProductStockDialogState();
}

class _AddProductStockDialogState extends State<AddProductStockDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _quantityController = TextEditingController(text: '0');
  final _minimumController = TextEditingController(text: '0');
  ProductStockCategory _category = ProductStockCategory.other;
  int _bottleVolumeMl = 750;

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
      category: _category,
      bottleVolumeMl: _bottleVolumeMl,
      quantity: int.parse(_quantityController.text.trim()),
      minimum: int.parse(_minimumController.text.trim()),
    ));
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Agregar bebida al inventario'),
    content: Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              key: const Key('stock-name'),
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Nombre'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Escribe el nombre de la bebida.'
                  : null,
            ),
            DropdownButtonFormField<ProductStockCategory>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Categoría'),
              items: ProductStockCategory.values
                  .map(
                    (category) => DropdownMenuItem(
                      value: category,
                      child: Text(category.label),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _category = value);
              },
            ),
            DropdownButtonFormField<int>(
              initialValue: _bottleVolumeMl,
              decoration: const InputDecoration(labelText: 'Tamaño de botella'),
              items: const [750, 950]
                  .map(
                    (size) =>
                        DropdownMenuItem(value: size, child: Text('$size ml')),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _bottleVolumeMl = value);
                }
              },
            ),
            TextFormField(
              key: const Key('stock-quantity'),
              controller: _quantityController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Botellas disponibles',
              ),
              validator: _validateCount,
            ),
            TextFormField(
              key: const Key('stock-minimum'),
              controller: _minimumController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Mínimo de alerta (botellas)',
              ),
              validator: _validateCount,
            ),
          ],
        ),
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

  String? _validateCount(String? value) {
    final count = int.tryParse(value?.trim() ?? '');
    return count == null || count < 0
        ? 'Escribe una cantidad entera de cero o más.'
        : null;
  }
}
