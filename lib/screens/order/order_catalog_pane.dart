import 'package:flutter/material.dart';

import '../../models/restaurant_models.dart';
import '../../shared/app_sizer.dart';
import 'order_category_selector.dart';
import 'order_product_grid.dart';

/// Compone el selector de categorías y la cuadrícula para pantallas amplias.
class OrderCatalogPane extends StatelessWidget {
  const OrderCatalogPane({
    super.key,
    required this.categories,
    required this.selectedCategoryId,
    required this.onCategorySelected,
    required this.products,
    required this.quantityFor,
    required this.onAdd,
  });

  final List<MenuCategory> categories;
  final String? selectedCategoryId;
  final ValueChanged<String?> onCategorySelected;
  final List<Product> products;
  final int Function(Product product) quantityFor;
  final ValueChanged<Product> onAdd;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Catálogo',
        style: Theme.of(context).textTheme.titleLarge
            ?.copyWith(fontWeight: FontWeight.bold),
      ),
      SizedBox(height: AppSizer.h(12)),
      SizedBox(
        height: AppSizer.h(46),
        child: OrderCategorySelector(
          categories: categories,
          selectedCategoryId: selectedCategoryId,
          onSelected: onCategorySelected,
        ),
      ),
      SizedBox(height: AppSizer.h(8)),
      Expanded(
        child: OrderProductGrid(
          products: products,
          compact: false,
          quantityFor: quantityFor,
          onAdd: onAdd,
        ),
      ),
    ],
  );
}
