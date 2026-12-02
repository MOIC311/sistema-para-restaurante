import 'package:flutter/material.dart';

import '../../models/restaurant_models.dart';
import '../../shared/app_colors.dart';
import '../../shared/app_sizer.dart';
import '../../shared/app_text_styles.dart';
import 'product_stock_row.dart';

/// Presenta una categoría de bebidas y el total de unidades de sus productos.
class ProductStockCategorySection extends StatelessWidget {
  const ProductStockCategorySection({
    super.key,
    required this.category,
    required this.products,
    required this.canAdjust,
    required this.onAdjust,
  });

  final ProductStockCategory category;
  final List<ProductStock> products;
  final bool canAdjust;
  final void Function(String productId, int change) onAdjust;

  @override
  Widget build(BuildContext context) {
    final total = products.fold<int>(
      0,
      (sum, product) => sum + product.quantity,
    );
    final units = products.map((product) => product.unit).toSet();
    final unitLabel = units.length == 1 ? units.single : 'unidades';

    return Card(
      child: Padding(
        padding: EdgeInsets.all(AppSizer.w(16).clamp(16, 24).toDouble()),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.local_drink_outlined, color: AppColors.orange),
                SizedBox(width: AppSizer.w(10)),
                Expanded(
                  child: Text(
                    category.label,
                    style: AppTextStyles.txtStyle20w600,
                  ),
                ),
                Text(
                  '$total $unitLabel',
                  style: AppTextStyles.txtStyle14w401.copyWith(
                    color: AppColors.ink,
                  ),
                ),
              ],
            ),
            Divider(height: AppSizer.h(20)),
            for (var index = 0; index < products.length; index++) ...[
              if (index > 0) Divider(height: AppSizer.h(16)),
              ProductStockRow(
                product: products[index],
                canAdjust: canAdjust,
                onAdjust: (change) => onAdjust(products[index].id, change),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
