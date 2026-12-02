import 'package:flutter/material.dart';

import '../controllers/restaurant_controller.dart';
import '../models/restaurant_models.dart';
import '../shared/app_colors.dart';
import '../shared/app_sizer.dart';
import '../shared/app_text_styles.dart';
import 'product_stock/add_product_stock_dialog.dart';
import 'product_stock/product_stock_category_section.dart';

/// Agrupa las existencias de bebidas por categoría y permite contar botellas.
class ProductStockScreen extends StatelessWidget {
  const ProductStockScreen({super.key, required this.controller});

  final RestaurantController controller;

  @override
  Widget build(BuildContext context) {
    final products = controller.productStocks;
    final total = products.fold<int>(
      0,
      (sum, product) => sum + product.quantity,
    );
    final totalMilliliters = products.fold<double>(
      0,
      (sum, product) => sum + product.totalMilliliters,
    );
    final categories = ProductStockCategory.values
        .map(
          (category) => (
            category: category,
            products: products
                .where((product) => product.category == category)
                .toList(),
          ),
        )
        .where((section) => section.products.isNotEmpty);

    return ListView(
      padding: EdgeInsets.all(AppSizer.w(20).clamp(20, 32).toDouble()),
      children: [
        Text(
          'Bebidas en inventario',
          style: AppTextStyles.txtStyle28w600.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: AppSizer.h(4)),
        Text(
          'Conteo de botellas, volumen disponible y alertas de faltantes.',
          style: AppTextStyles.txtStyle16w401,
        ),
        if (controller.canManageProductStock) ...[
          SizedBox(height: AppSizer.h(12)),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.icon(
              key: const Key('add-product-stock'),
              onPressed: () => _addStock(context),
              icon: const Icon(Icons.add),
              label: const Text('Agregar bebida'),
            ),
          ),
        ],
        SizedBox(height: AppSizer.h(16)),
        Card(
          child: Padding(
            padding: EdgeInsets.all(AppSizer.w(18).clamp(18, 24).toDouble()),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.inventory_2_outlined,
                      color: AppColors.orange,
                      size: AppSizer.sp(28),
                    ),
                    SizedBox(width: AppSizer.w(12)),
                    Expanded(
                      child: Text(
                        'Existencias totales',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.txtStyle16w600,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: AppSizer.h(8)),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    '$total botellas',
                    style: AppTextStyles.txtStyle20w600,
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    '${totalMilliliters.toStringAsFixed(0)} ml disponibles',
                    style: AppTextStyles.txtStyle14w401,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (products.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'No hay bebidas registradas en inventario. Agrega las '
                'existencias reales para empezar el conteo.',
              ),
            ),
          ),
        for (final section in categories)
          ProductStockCategorySection(
            category: section.category,
            products: section.products,
            canAdjust: controller.canManageProductStock,
            onAdjust: controller.adjustProductStock,
          ),
      ],
    );
  }

  Future<void> _addStock(BuildContext context) async {
    final draft =
        await showDialog<
          ({
            String name,
            ProductStockCategory category,
            int bottleVolumeMl,
            int quantity,
            int minimum,
          })
        >(context: context, builder: (_) => const AddProductStockDialog());
    if (draft == null || !context.mounted) return;
    try {
      controller.addProductStock(
        name: draft.name,
        category: draft.category,
        bottleVolumeMl: draft.bottleVolumeMl,
        quantity: draft.quantity,
        minimum: draft.minimum,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bebida agregada al inventario.')),
      );
    } on ArgumentError catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.message?.toString() ?? 'Datos inválidos.'),
        ),
      );
    }
  }
}
