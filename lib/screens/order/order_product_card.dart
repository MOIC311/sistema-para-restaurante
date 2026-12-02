import 'package:flutter/material.dart';

import '../../models/restaurant_models.dart';
import '../../shared/app_colors.dart';
import '../../shared/app_sizer.dart';
import '../../shared/formatters.dart';

/// Muestra un producto y permite agregarlo al pedido.
class OrderProductCard extends StatelessWidget {
  const OrderProductCard({
    super.key,
    required this.product,
    required this.quantity,
    required this.onAdd,
  });

  final Product product;
  final int quantity;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final color = product.area == PreparationArea.kitchen
        ? AppColors.blue
        : AppColors.purple;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onAdd,
        child: Padding(
          // Ajusta el padding para redistribuir el espacio dentro de la tarjeta.
          padding: EdgeInsets.all(AppSizer.w(12).clamp(12, 16).toDouble()),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Ajusta AppSizer.sp(19) para cambiar el tamaño del icono.
                  Icon(
                    product.area == PreparationArea.kitchen
                        ? Icons.soup_kitchen_outlined
                        : Icons.local_bar_outlined,
                    color: color,
                    size: AppSizer.sp(19),
                  ),
                  const Spacer(),
                  if (quantity > 0)
                    CircleAvatar(
                      radius: AppSizer.w(12).clamp(12, 16).toDouble(),
                      backgroundColor: color,
                      child: Text(
                        '$quantity',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: AppSizer.sp(12),
                        ),
                      ),
                    ),
                ],
              ),
              const Spacer(),
              Text(
                product.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              if (product.description.isNotEmpty)
                Text(
                  product.description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              SizedBox(height: AppSizer.h(5)),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      formatCurrency(product.price),
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  // Ajusta AppSizer.sp(22) para cambiar el tamaño del botón icono.
                  Icon(Icons.add_circle, color: color, size: AppSizer.sp(22)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
