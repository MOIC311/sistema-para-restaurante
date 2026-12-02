import 'package:flutter/material.dart';

import '../../models/restaurant_models.dart';
import '../../shared/app_colors.dart';
import '../../shared/app_sizer.dart';
import '../../shared/app_text_styles.dart';
import '../inventory/stock_count_field.dart';

/// Muestra el conteo de un producto con controles para sumar o restar botellas.
class ProductStockRow extends StatelessWidget {
  const ProductStockRow({
    super.key,
    required this.product,
    required this.canAdjust,
    required this.onAdjust,
  });

  final ProductStock product;
  final bool canAdjust;
  final ValueChanged<int> onAdjust;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              product.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.txtStyle16w600,
            ),
            SizedBox(height: AppSizer.h(4)),
            Text(
              '${product.quantity} ${product.unit} · mínimo ${product.minimum}',
              style: AppTextStyles.txtStyle14w401.copyWith(
                color: product.isLow ? AppColors.danger : AppColors.ink,
              ),
            ),
            Text(
              '${product.openBottleMl > 0 ? 'Botella abierta: ${product.openBottleMl.toStringAsFixed(0)} ml · ' : ''}'
              '${product.bottleVolumeMl} ml por botella',
              style: AppTextStyles.txtStyle12w500,
            ),
            if (product.isLow)
              Text(
                'Existencia baja',
                style: AppTextStyles.txtStyle12w500.copyWith(
                  color: AppColors.danger,
                ),
              ),
          ],
        ),
      ),
      if (canAdjust) ...[
        IconButton(
          key: ValueKey('product-stock-decrease-${product.id}'),
          tooltip: 'Restar una ${product.unit}',
          onPressed: product.quantity == 0 ? null : () => onAdjust(-1),
          icon: const Icon(Icons.remove_circle_outline),
          color: AppColors.danger,
        ),
        SizedBox(
          width: AppSizer.w(108).clamp(100, 116).toDouble(),
          child: StockCountField(
            itemId: product.id,
            quantity: product.quantity.toDouble(),
            unit: product.unit,
            allowDecimals: false,
            onSave: (quantity) => onAdjust(quantity.toInt() - product.quantity),
          ),
        ),
        IconButton(
          key: ValueKey('product-stock-increase-${product.id}'),
          tooltip: 'Agregar una ${product.unit}',
          onPressed: () => onAdjust(1),
          icon: const Icon(Icons.add_circle_outline),
          color: AppColors.success,
        ),
      ],
    ],
  );
}
