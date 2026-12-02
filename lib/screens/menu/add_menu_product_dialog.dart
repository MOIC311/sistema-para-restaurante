import 'package:flutter/material.dart';

import '../../models/menu_product_draft.dart';
import '../../models/restaurant_models.dart';
import '../../shared/app_sizer.dart';

/// Solicita y valida los campos necesarios para agregar o modificar un producto.
class AddMenuProductDialog extends StatefulWidget {
  const AddMenuProductDialog({
    super.key,
    required this.categories,
    this.initialProduct,
  });

  final List<MenuCategory> categories;
  final Product? initialProduct;

  @override
  State<AddMenuProductDialog> createState() => _AddMenuProductDialogState();
}

class _AddMenuProductDialogState extends State<AddMenuProductDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final List<_RecipeRow> _recipeRows = [];
  String? _categoryId;
  String? _recipeError;

  bool get _isEditing => widget.initialProduct != null;

  @override
  void initState() {
    super.initState();
    final product = widget.initialProduct;
    if (product != null) {
      _nameController.text = product.name;
      _descriptionController.text = product.description;
      _priceController.text = product.price.toStringAsFixed(2);
      _categoryId = product.categoryId;
      for (final ingredient in product.recipe) {
        _recipeRows.add(_RecipeRow.fromIngredient(ingredient));
      }
    } else if (widget.categories.isNotEmpty) {
      _categoryId = widget.categories.first.id;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    for (final row in _recipeRows) {
      row.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final recipe = <RecipeIngredient>[];
    for (final row in _recipeRows) {
      final name = row.name.text.trim();
      final amountText = row.quantity.text.trim();
      if (name.isEmpty && amountText.isEmpty) continue;
      final amount = double.tryParse(amountText);
      if (name.isEmpty || amount == null || !amount.isFinite || amount <= 0) {
        setState(() {
          _recipeError =
              'Completa el ingrediente y una cantidad válida mayor que cero.';
        });
        return;
      }
      recipe.add(
        RecipeIngredient(name: name, quantity: amount, unit: row.unit),
      );
    }
    Navigator.pop(
      context,
      MenuProductDraft(
        name: _nameController.text,
        description: _descriptionController.text,
        categoryId: _categoryId!,
        price: double.parse(_priceController.text.trim()),
        recipe: List.unmodifiable(recipe),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(_isEditing ? 'Modificar producto' : 'Agregar a la carta'),
    content: SizedBox(
      width: AppSizer.w(380).clamp(280, 440).toDouble(),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                key: const Key('menu-product-name'),
                controller: _nameController,
                autofocus: !_isEditing,
                maxLength: 60,
                decoration: const InputDecoration(labelText: 'Nombre'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Escribe el nombre del producto.'
                    : null,
              ),
              TextFormField(
                key: const Key('menu-product-description'),
                controller: _descriptionController,
                maxLength: 120,
                decoration: const InputDecoration(
                  labelText: 'Descripción (opcional)',
                ),
              ),
              DropdownButtonFormField<String>(
                key: const Key('menu-product-category'),
                initialValue: _categoryId,
                decoration: const InputDecoration(labelText: 'Menú'),
                items: widget.categories
                    .map(
                      (category) => DropdownMenuItem(
                        value: category.id,
                        child: Text(category.name),
                      ),
                    )
                    .toList(),
                onChanged: widget.categories.isEmpty
                    ? null
                    : (categoryId) => setState(() => _categoryId = categoryId),
                validator: (value) =>
                    value == null ? 'Selecciona una categoría.' : null,
              ),
              TextFormField(
                key: const Key('menu-product-price'),
                controller: _priceController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Precio',
                  prefixText: '\$ ',
                ),
                validator: (value) {
                  final price = double.tryParse(value?.trim() ?? '');
                  if (price == null || !price.isFinite || price <= 0) {
                    return 'Escribe un precio mayor que cero.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Receta por porción',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  IconButton(
                    key: const Key('add-recipe-ingredient'),
                    tooltip: 'Agregar ingrediente',
                    onPressed: () => setState(() {
                      _recipeRows.add(_RecipeRow());
                      _recipeError = null;
                    }),
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Registra cantidades en gramos o mililitros. El nombre debe '
                  'coincidir con un producto del inventario para descontarlo. '
                  'En bebidas, 1 oz ≈ 29.57 ml y 2 oz ≈ 59.15 ml; registra '
                  'la medida de la porción chica o grande.',
                ),
              ),
              for (var index = 0; index < _recipeRows.length; index++)
                _buildRecipeRow(index),
              if (_recipeError != null)
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _recipeError!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton(
        onPressed: widget.categories.isEmpty ? null : _save,
        child: Text(_isEditing ? 'Guardar cambios' : 'Agregar'),
      ),
    ],
  );

  Widget _buildRecipeRow(int index) {
    final row = _recipeRows[index];
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: TextField(
              key: ValueKey('recipe-name-$index'),
              controller: row.name,
              decoration: const InputDecoration(
                labelText: 'Ingrediente',
                isDense: true,
              ),
              onChanged: (_) => setState(() => _recipeError = null),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: TextField(
              key: ValueKey('recipe-quantity-$index'),
              controller: row.quantity,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Cantidad',
                isDense: true,
              ),
              onChanged: (_) => setState(() => _recipeError = null),
            ),
          ),
          const SizedBox(width: 4),
          DropdownButton<RecipeUnit>(
            key: ValueKey('recipe-unit-$index'),
            value: row.unit,
            items: RecipeUnit.values
                .map(
                  (unit) => DropdownMenuItem(
                    value: unit,
                    child: Text(unit.abbreviation),
                  ),
                )
                .toList(),
            onChanged: (unit) {
              if (unit != null) setState(() => row.unit = unit);
            },
          ),
          PopupMenuButton<int>(
            key: ValueKey('recipe-ounce-size-$index'),
            tooltip: 'Medida de bebida',
            icon: const Icon(Icons.local_bar_outlined),
            itemBuilder: (context) => const [
              PopupMenuItem(value: 1, child: Text('1 oz · chico')),
              PopupMenuItem(value: 2, child: Text('2 oz · grande')),
            ],
            onSelected: (ounces) => setState(() {
              row.unit = RecipeUnit.milliliters;
              row.quantity.text = (ounces * 29.5735).toStringAsFixed(2);
              _recipeError = null;
            }),
          ),
          IconButton(
            tooltip: 'Quitar ingrediente',
            onPressed: () => setState(() {
              row.dispose();
              _recipeRows.removeAt(index);
              _recipeError = null;
            }),
            icon: const Icon(Icons.remove_circle_outline),
          ),
        ],
      ),
    );
  }
}

class _RecipeRow {
  _RecipeRow()
    : name = TextEditingController(),
      quantity = TextEditingController();

  _RecipeRow.fromIngredient(RecipeIngredient ingredient)
    : name = TextEditingController(text: ingredient.name),
      quantity = TextEditingController(text: ingredient.quantity.toString()),
      unit = ingredient.unit;

  final TextEditingController name;
  final TextEditingController quantity;
  RecipeUnit unit = RecipeUnit.grams;

  void dispose() {
    name.dispose();
    quantity.dispose();
  }
}
