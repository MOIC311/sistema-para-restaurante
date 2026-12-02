import 'package:flutter/material.dart';

import '../../models/restaurant_models.dart';
import '../../shared/app_sizer.dart';
import 'menu_product_tile.dart';

/// Agrupa los productos de una categoría y muestra su cantidad.
class MenuCategorySection extends StatelessWidget {
  const MenuCategorySection({
    super.key,
    required this.category,
    required this.products,
    required this.onEditProduct,
    required this.onDeleteProduct,
  });

  final MenuCategory category;
  final List<Product> products;
  final ValueChanged<Product> onEditProduct;
  final ValueChanged<Product> onDeleteProduct;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          // Ajusta el padding para redistribuir el encabezado de cada menú.
          padding: EdgeInsets.all(AppSizer.w(16)),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  category.name,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Text(
                '${products.length} ${products.length == 1 ? 'producto' : 'productos'}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        if (products.isEmpty)
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('Aún no hay productos en esta categoría.'),
            ),
          )
        else
          ...products.map(
            (product) => MenuProductTile(
              product: product,
              onEdit: () => onEditProduct(product),
              onDelete: () => onDeleteProduct(product),
            ),
          ),
      ],
    ),
  );
}
