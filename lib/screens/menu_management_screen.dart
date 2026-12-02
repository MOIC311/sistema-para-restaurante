import 'package:flutter/material.dart';

import '../controllers/restaurant_controller.dart';
import '../models/menu_product_draft.dart';
import '../models/restaurant_models.dart';
import '../shared/app_sizer.dart';
import 'menu/add_menu_product_dialog.dart';
import 'menu/delete_menu_product_dialog.dart';
import 'menu/menu_category_section.dart';

/// Agrupa los productos por categoría y maneja las acciones de alta y baja.
class MenuManagementScreen extends StatelessWidget {
  const MenuManagementScreen({super.key, required this.controller});

  final RestaurantController controller;

  Future<void> _addProduct(BuildContext context) async {
    final draft = await showDialog<MenuProductDraft>(
      context: context,
      builder: (_) => AddMenuProductDialog(categories: controller.categories),
    );
    if (draft == null || !context.mounted) return;
    controller.addMenuProduct(
      name: draft.name,
      description: draft.description,
      categoryId: draft.categoryId,
      price: draft.price,
      recipe: draft.recipe,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Producto agregado a la carta.')),
    );
  }

  Future<void> _editProduct(BuildContext context, Product product) async {
    final draft = await showDialog<MenuProductDraft>(
      context: context,
      builder: (_) => AddMenuProductDialog(
        categories: controller.categories,
        initialProduct: product,
      ),
    );
    if (draft == null || !context.mounted) return;
    controller.updateMenuProduct(
      productId: product.id,
      name: draft.name,
      description: draft.description,
      categoryId: draft.categoryId,
      price: draft.price,
      recipe: draft.recipe,
    );
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Producto actualizado.')));
  }

  Future<void> _deleteProduct(BuildContext context, Product product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => DeleteMenuProductDialog(productName: product.name),
    );
    if (confirmed != true || !context.mounted) return;
    controller.removeMenuProduct(product.id);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Producto eliminado de la carta.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final products = controller.products;
    return ListView(
      padding: EdgeInsets.all(AppSizer.w(20).clamp(20, 32).toDouble()),
      children: [
        Text(
          'Cartas de comida y bebida',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        SizedBox(height: AppSizer.h(6)),
        Text(
          'Registra recetas por porción con cantidades en gramos o mililitros. '
          'El inventario se descuenta al enviar el pedido.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        SizedBox(height: AppSizer.h(18)),
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton.icon(
            onPressed: () => _addProduct(context),
            icon: const Icon(Icons.add),
            label: const Text('Agregar producto'),
          ),
        ),
        SizedBox(height: AppSizer.h(16)),
        for (final category in controller.categories) ...[
          MenuCategorySection(
            category: category,
            products: products
                .where((product) => product.categoryId == category.id)
                .toList(),
            onEditProduct: (product) => _editProduct(context, product),
            onDeleteProduct: (product) => _deleteProduct(context, product),
          ),
          SizedBox(height: AppSizer.h(12)),
        ],
      ],
    );
  }
}
