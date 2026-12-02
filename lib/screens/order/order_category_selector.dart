import 'package:flutter/material.dart';

import '../../models/restaurant_models.dart';
import '../../shared/app_sizer.dart';

/// Permite filtrar el catálogo de productos por categoría.
class OrderCategorySelector extends StatelessWidget {
  const OrderCategorySelector({
    super.key,
    required this.categories,
    required this.selectedCategoryId,
    required this.onSelected,
  });

  final List<MenuCategory> categories;
  final String? selectedCategoryId;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) => ListView(
    scrollDirection: Axis.horizontal,
    children: [
      Padding(
        padding: EdgeInsets.only(right: AppSizer.w(8)),
        child: ChoiceChip(
          label: const Text('Todo'),
          selected: selectedCategoryId == null,
          onSelected: (_) => onSelected(null),
        ),
      ),
      ...categories.map(
        (category) => Padding(
          padding: EdgeInsets.only(right: AppSizer.w(8)),
          child: ChoiceChip(
            label: Text(category.name),
            selected: selectedCategoryId == category.id,
            onSelected: (_) => onSelected(category.id),
          ),
        ),
      ),
    ],
  );
}
