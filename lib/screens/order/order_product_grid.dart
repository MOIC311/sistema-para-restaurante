import 'package:flutter/material.dart';

import '../../models/restaurant_models.dart';
import '../../shared/app_sizer.dart';
import 'order_product_card.dart';

/// Construye una cuadrícula adaptable de tarjetas a partir de una lista.
class OrderProductGrid extends StatelessWidget {
  const OrderProductGrid({
    super.key,
    required this.products,
    required this.compact,
    required this.quantityFor,
    required this.onAdd,
  });

  final List<Product> products;
  final bool compact;
  final int Function(Product product) quantityFor;
  final ValueChanged<Product> onAdd;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = compact
          ? (constraints.maxWidth > 560 ? 3 : 2)
          : (constraints.maxWidth > 900 ? 3 : 2);
      return GridView.builder(
        itemCount: products.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          crossAxisSpacing: AppSizer.w(10),
          mainAxisSpacing: AppSizer.h(10),
          childAspectRatio: compact ? 1.15 : 1.35,
        ),
        itemBuilder: (context, index) {
          final product = products[index];
          return OrderProductCard(
            product: product,
            quantity: quantityFor(product),
            onAdd: () => onAdd(product),
          );
        },
      );
    },
  );
}
