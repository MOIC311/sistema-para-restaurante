import 'package:flutter/foundation.dart';

import '../models/restaurant_models.dart';

class OrderController extends ChangeNotifier {
  OrderController({
    required this.tableId,
    required this.products,
    required this.categories,
  });

  final int tableId;
  final List<Product> products;
  final List<MenuCategory> categories;
  String? selectedCategoryId;
  final Map<String, int> _quantities = {};
  final Map<String, String> _notes = {};

  List<Product> get visibleProducts => products
      .where(
        (product) =>
            product.isAvailable &&
            (selectedCategoryId == null ||
                product.categoryId == selectedCategoryId),
      )
      .toList();

  List<OrderDraftItem> get items => _quantities.entries
      .where((entry) => entry.value > 0)
      .map(
        (entry) => OrderDraftItem(
          product: products.firstWhere((product) => product.id == entry.key),
          quantity: entry.value,
          note: _notes[entry.key] ?? '',
        ),
      )
      .toList();

  int quantityFor(Product product) => _quantities[product.id] ?? 0;

  double get total =>
      items.fold(0, (sum, item) => sum + item.product.price * item.quantity);

  void selectCategory(String? categoryId) {
    selectedCategoryId = categoryId;
    notifyListeners();
  }

  void changeQuantity(Product product, int change) {
    final next = quantityFor(product) + change;
    if (next <= 0) {
      _quantities.remove(product.id);
      _notes.remove(product.id);
    } else {
      _quantities[product.id] = next;
    }
    notifyListeners();
  }

  void setNote(Product product, String note) {
    if (quantityFor(product) == 0) return;
    _notes[product.id] = note.trim();
    notifyListeners();
  }

  void clear() {
    _quantities.clear();
    _notes.clear();
    notifyListeners();
  }
}
