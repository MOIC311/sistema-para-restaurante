import 'restaurant_models.dart';

class MenuProductDraft {
  const MenuProductDraft({
    required this.name,
    required this.description,
    required this.categoryId,
    required this.price,
    required this.recipe,
  });

  final String name;
  final String description;
  final String categoryId;
  final double price;
  final List<RecipeIngredient> recipe;
}
