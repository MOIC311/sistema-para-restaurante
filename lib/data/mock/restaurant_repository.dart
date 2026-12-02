import 'dart:convert';

import 'package:flutter/services.dart';

import '../../models/restaurant_models.dart';

class RestaurantData {
  const RestaurantData({
    required this.roles,
    required this.tables,
    required this.categories,
    required this.products,
    required this.inventory,
    required this.productStocks,
  });

  final List<UserRole> roles;
  final List<RestaurantTable> tables;
  final List<MenuCategory> categories;
  final List<Product> products;
  final List<InventoryProduct> inventory;
  final List<ProductStock> productStocks;
}

class RestaurantRepository {
  Future<RestaurantData> load() async {
    final results = await Future.wait([
      rootBundle.loadString('assets/mock/roles.json'),
      rootBundle.loadString('assets/mock/tables.json'),
      rootBundle.loadString('assets/mock/categories.json'),
      rootBundle.loadString('assets/mock/products.json'),
      rootBundle.loadString('assets/mock/inventory.json'),
      rootBundle.loadString('assets/mock/product_stock.json'),
    ]);

    final rolesJson = _decodeList(results[0], 'roles');
    final tablesJson = _decodeList(results[1], 'tables');
    final categoriesJson = _decodeList(results[2], 'categories');
    final productsJson = _decodeList(results[3], 'products');
    final inventoryJson = _decodeList(results[4], 'inventory');
    final productStocksJson = _decodeList(results[5], 'productStocks');

    return RestaurantData(
      roles: rolesJson
          .where((role) => role['isActive'] as bool)
          .map((role) => UserRole.fromId(role['id'] as String))
          .toList(),
      tables: tablesJson.map(RestaurantTable.fromJson).toList(),
      categories: categoriesJson.map(MenuCategory.fromJson).toList(),
      products: productsJson.map(Product.fromJson).toList(),
      inventory: inventoryJson.map(InventoryProduct.fromJson).toList(),
      productStocks: productStocksJson.map(ProductStock.fromJson).toList(),
    );
  }

  List<Map<String, dynamic>> _decodeList(String source, String key) {
    final decoded = jsonDecode(source) as Map<String, dynamic>;
    final values = decoded[key] as List<dynamic>;
    return values.cast<Map<String, dynamic>>();
  }
}
