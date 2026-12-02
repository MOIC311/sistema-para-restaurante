import 'package:flutter/material.dart';

import '../../models/restaurant_models.dart';
import '../../shared/app_sizer.dart';
import '../../shared/formatters.dart';

/// Muestra un producto, su precio y la acción para eliminarlo.
class MenuProductTile extends StatelessWidget {
  const MenuProductTile({
    super.key,
    required this.product,
    required this.onEdit,
    required this.onDelete,
  });

  final Product product;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.symmetric(horizontal: AppSizer.w(12)),
    title: Text(product.name),
    subtitle: product.description.isEmpty
        ? null
        : Text(
            product.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
    leading: Icon(
      product.area == PreparationArea.kitchen
          ? Icons.restaurant
          : Icons.local_cafe_outlined,
      size: AppSizer.sp(24),
    ),
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          formatCurrency(product.price),
          style: Theme.of(context).textTheme.titleSmall,
        ),
        IconButton(
          key: ValueKey('edit-${product.id}'),
          tooltip: 'Modificar ${product.name}',
          onPressed: onEdit,
          icon: const Icon(Icons.edit_outlined),
        ),
        IconButton(
          key: ValueKey('delete-${product.id}'),
          tooltip: 'Eliminar ${product.name}',
          onPressed: onDelete,
          icon: const Icon(Icons.delete_outline),
        ),
      ],
    ),
  );
}
