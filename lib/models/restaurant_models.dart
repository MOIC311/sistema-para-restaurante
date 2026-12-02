enum UserRole {
  waiter('waiter', 'Mesero', 'Mesas y pedidos'),
  admin('admin', 'Administrador', 'Panel de operación'),
  inventory('inventory', 'Inventario', 'Conteos y existencias'),
  chef('chef', 'Chef', 'Comandas de cocina'),
  bartender('bartender', 'Bartender', 'Comandas de barra');

  const UserRole(this.id, this.label, this.description);

  final String id;
  final String label;
  final String description;

  static UserRole fromId(String id) =>
      UserRole.values.firstWhere((role) => role.id == id);
}

enum TableStatus {
  free('Libre', 'Disponible'),
  occupied('Ocupada', 'Cuenta abierta'),
  preparing('En preparación', 'Comanda en curso'),
  ready('Lista', 'Productos listos'),
  billRequested('Solicita cuenta', 'Cobro solicitado');

  const TableStatus(this.label, this.description);

  final String label;
  final String description;
}

enum PreparationArea {
  kitchen('Cocina'),
  bar('Barra');

  const PreparationArea(this.label);

  final String label;
}

enum ItemStatus {
  pending('Pendiente'),
  preparing('Preparando'),
  ready('Listo'),
  delivered('Entregado');

  const ItemStatus(this.label);

  final String label;
}

enum ProductStockCategory {
  beers('beers', 'Cervezas'),
  softDrinks('soft-drinks', 'Refrescos'),
  rum('rum', 'Ron'),
  vodka('vodka', 'Vodka'),
  liqueurs('liqueurs', 'Licores'),
  other('other', 'Otros');

  const ProductStockCategory(this.id, this.label);

  final String id;
  final String label;

  static ProductStockCategory fromId(String id) =>
      ProductStockCategory.values.firstWhere((category) => category.id == id);
}

enum PaymentMethod {
  cash('Efectivo'),
  card('Tarjeta'),
  transfer('Transferencia'),
  mixed('Mixto');

  const PaymentMethod(this.label);

  final String label;
}

class MenuCategory {
  const MenuCategory({required this.id, required this.name});

  final String id;
  final String name;

  factory MenuCategory.fromJson(Map<String, dynamic> json) =>
      MenuCategory(id: json['id'] as String, name: json['name'] as String);
}

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.area,
    required this.price,
    required this.isAvailable,
    this.description = '',
    this.recipe = const [],
  });

  final String id;
  final String name;
  final String categoryId;
  final PreparationArea area;
  final double price;
  final bool isAvailable;
  final String description;
  final List<RecipeIngredient> recipe;

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: json['id'] as String,
    name: json['name'] as String,
    categoryId: json['categoryId'] as String,
    area: json['preparationArea'] == 'kitchen'
        ? PreparationArea.kitchen
        : PreparationArea.bar,
    price: (json['price'] as num).toDouble(),
    isAvailable: json['isAvailable'] as bool,
    description: json['description'] as String? ?? '',
    recipe: (json['recipe'] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>()
        .map(RecipeIngredient.fromJson)
        .toList(),
  );
}

enum RecipeUnit {
  grams('g', 'gramos'),
  milliliters('ml', 'mililitros');

  const RecipeUnit(this.abbreviation, this.label);

  final String abbreviation;
  final String label;
}

class RecipeIngredient {
  const RecipeIngredient({
    required this.name,
    required this.quantity,
    required this.unit,
  });

  final String name;
  final double quantity;
  final RecipeUnit unit;

  factory RecipeIngredient.fromJson(Map<String, dynamic> json) =>
      RecipeIngredient(
        name: json['name'] as String,
        quantity: (json['quantity'] as num).toDouble(),
        unit: json['unit'] == 'ml' ? RecipeUnit.milliliters : RecipeUnit.grams,
      );
}

class RestaurantTable {
  const RestaurantTable({
    required this.id,
    required this.initialStatus,
    this.server,
  });

  final int id;
  final TableStatus initialStatus;
  final String? server;

  factory RestaurantTable.fromJson(Map<String, dynamic> json) {
    final status = switch (json['status'] as String) {
      'occupied' => TableStatus.occupied,
      'preparing' => TableStatus.preparing,
      'ready' => TableStatus.ready,
      'billRequested' => TableStatus.billRequested,
      _ => TableStatus.free,
    };
    return RestaurantTable(
      id: json['id'] as int,
      initialStatus: status,
      server: json['server'] as String?,
    );
  }
}

class OrderDraftItem {
  const OrderDraftItem({
    required this.product,
    required this.quantity,
    this.note = '',
  });

  final Product product;
  final int quantity;
  final String note;
}

class TicketItem {
  const TicketItem({
    required this.id,
    required this.productId,
    required this.name,
    required this.categoryId,
    required this.area,
    required this.quantity,
    required this.price,
    required this.note,
    required this.status,
  });

  final String id;
  final String productId;
  final String name;
  final String categoryId;
  final PreparationArea area;
  final int quantity;
  final double price;
  final String note;
  final ItemStatus status;

  double get total => price * quantity;

  TicketItem copyWith({ItemStatus? status}) => TicketItem(
    id: id,
    productId: productId,
    name: name,
    categoryId: categoryId,
    area: area,
    quantity: quantity,
    price: price,
    note: note,
    status: status ?? this.status,
  );
}

class Ticket {
  const Ticket({
    required this.number,
    required this.tableId,
    required this.waiter,
    required this.createdAt,
    required this.items,
  });

  final int number;
  final int tableId;
  final String waiter;
  final DateTime createdAt;
  final List<TicketItem> items;

  double get total => items.fold(0, (sum, item) => sum + item.total);

  Ticket copyWith({List<TicketItem>? items}) => Ticket(
    number: number,
    tableId: tableId,
    waiter: waiter,
    createdAt: createdAt,
    items: items ?? this.items,
  );
}

class PaymentAllocation {
  const PaymentAllocation({required this.method, required this.amount});

  final PaymentMethod method;
  final double amount;
}

class PaymentRecord {
  const PaymentRecord({
    required this.tableId,
    required this.total,
    required this.paidAt,
    required this.allocations,
    this.soldItems = const [],
  });

  final int tableId;
  final double total;
  final DateTime paidAt;
  final List<PaymentAllocation> allocations;
  final List<SoldProduct> soldItems;

  PaymentMethod get method =>
      allocations.length == 1 ? allocations.single.method : PaymentMethod.mixed;
}

class SoldProduct {
  const SoldProduct({
    required this.productId,
    required this.name,
    required this.quantity,
  });

  final String productId;
  final String name;
  final int quantity;
}

class InventoryProduct {
  const InventoryProduct({
    required this.name,
    required this.unit,
    required this.quantity,
    required this.minimum,
  });

  final String name;
  final String unit;
  final double quantity;
  final double minimum;

  bool get isLow => quantity <= minimum;

  InventoryProduct copyWith({double? quantity}) => InventoryProduct(
    name: name,
    unit: unit,
    quantity: quantity ?? this.quantity,
    minimum: minimum,
  );

  factory InventoryProduct.fromJson(Map<String, dynamic> json) =>
      InventoryProduct(
        name: json['name'] as String,
        unit: json['unit'] as String,
        quantity: (json['quantity'] as num).toDouble(),
        minimum: (json['minimum'] as num).toDouble(),
      );
}

class ProductStock {
  const ProductStock({
    required this.id,
    required this.name,
    required this.category,
    required this.unit,
    required this.quantity,
    required this.minimum,
    this.bottleVolumeMl = 750,
    this.openBottleMl = 0,
  });

  final String id;
  final String name;
  final ProductStockCategory category;
  final String unit;
  final int quantity;
  final int minimum;
  final int bottleVolumeMl;
  final double openBottleMl;

  double get totalMilliliters => quantity * bottleVolumeMl + openBottleMl;

  bool get isLow => totalMilliliters <= minimum * bottleVolumeMl;

  ProductStock copyWith({
    int? quantity,
    int? bottleVolumeMl,
    double? openBottleMl,
  }) => ProductStock(
    id: id,
    name: name,
    category: category,
    unit: unit,
    quantity: quantity ?? this.quantity,
    minimum: minimum,
    bottleVolumeMl: bottleVolumeMl ?? this.bottleVolumeMl,
    openBottleMl: openBottleMl ?? this.openBottleMl,
  );

  factory ProductStock.fromJson(Map<String, dynamic> json) => ProductStock(
    id: json['id'] as String,
    name: json['name'] as String,
    category: ProductStockCategory.fromId(json['categoryId'] as String),
    unit: json['unit'] as String,
    quantity: (json['quantity'] as num).toInt(),
    minimum: (json['minimum'] as num).toInt(),
    bottleVolumeMl: (json['bottleVolumeMl'] as num?)?.toInt() ?? 750,
  );
}
