import 'package:flutter/foundation.dart';

import '../data/mock/restaurant_repository.dart';
import '../models/restaurant_models.dart';
import '../shared/app_log.dart';

class RestaurantController extends ChangeNotifier {
  RestaurantController(RestaurantData data)
    : roles = data.roles,
      tables = data.tables,
      categories = data.categories,
      _products = List.of(data.products),
      _inventory = List.of(data.inventory),
      _productStocks = List.of(data.productStocks);

  final List<UserRole> roles;
  final List<RestaurantTable> tables;
  final List<MenuCategory> categories;
  final List<Product> _products;
  final List<InventoryProduct> _inventory;
  final List<ProductStock> _productStocks;
  final List<Ticket> _tickets = [];
  final List<PaymentRecord> _payments = [];
  final Set<int> _paidTicketNumbers = {};
  final Set<int> _openAccounts = {};
  final Set<int> _closedTables = {};
  UserRole? currentRole;
  int _nextTicketNumber = 1042;
  int _nextItemNumber = 1;
  int _nextProductNumber = 1;

  List<Ticket> get tickets => List.unmodifiable(_tickets);
  List<Ticket> get activeTicketsForWaiter =>
      _tickets
          .where((ticket) => !_paidTicketNumbers.contains(ticket.number))
          .toList()
        ..sort((first, second) => second.createdAt.compareTo(first.createdAt));
  List<Product> get products => List.unmodifiable(_products);
  List<InventoryProduct> get inventory => List.unmodifiable(_inventory);
  List<ProductStock> get productStocks => List.unmodifiable(_productStocks);
  List<PaymentRecord> get payments => List.unmodifiable(_payments);

  List<PaymentRecord> paymentsForTable(int tableId) => _payments
      .where((payment) => payment.tableId == tableId)
      .toList(growable: false);

  bool get canManageProductStock =>
      currentRole == UserRole.admin || currentRole == UserRole.inventory;

  double get salesToday => _payments
      .where((payment) => _isToday(payment.paidAt))
      .fold<double>(0, (total, payment) => total + payment.total);

  Map<String, int> get soldProductsToday {
    final sold = <String, int>{};
    for (final payment in _payments.where(
      (payment) => _isToday(payment.paidAt),
    )) {
      for (final item in payment.soldItems) {
        sold.update(
          item.productId,
          (quantity) => quantity + item.quantity,
          ifAbsent: () => item.quantity,
        );
      }
    }
    return Map.unmodifiable(sold);
  }

  Map<PaymentMethod, double> get salesByMethodToday {
    final totals = <PaymentMethod, double>{};
    for (final payment in _payments.where(
      (payment) => _isToday(payment.paidAt),
    )) {
      for (final allocation in payment.allocations) {
        totals.update(
          allocation.method,
          (amount) => amount + allocation.amount,
          ifAbsent: () => allocation.amount,
        );
      }
    }
    return Map.unmodifiable(totals);
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  void adjustProductStock(String productId, int change) {
    if (!canManageProductStock) {
      logWarning(
        'Ajuste de existencias rechazado para ${currentRole?.id ?? 'ninguno'}.',
      );
      throw StateError(
        'Solo administración o inventario pueden ajustar existencias.',
      );
    }
    if (change == 0) {
      logWarning('Ajuste de existencias rechazado: cambio igual a cero.');
      throw ArgumentError.value(
        change,
        'change',
        'El cambio no puede ser cero.',
      );
    }

    final index = _productStocks.indexWhere(
      (product) => product.id == productId,
    );
    if (index < 0) {
      logWarning('Ajuste rechazado: producto $productId inexistente.');
      throw ArgumentError.value(
        productId,
        'productId',
        'El producto no existe.',
      );
    }
    final product = _productStocks[index];
    final nextQuantity = product.quantity + change;
    if (nextQuantity < 0) {
      logWarning(
        'Ajuste rechazado para ${product.name}: existencia menor que cero.',
      );
      throw StateError('La existencia no puede ser menor que cero.');
    }

    _productStocks[index] = product.copyWith(quantity: nextQuantity);
    logInfo(
      'Existencia de ${product.name} actualizada a $nextQuantity '
      '${product.unit}.',
    );
    notifyListeners();
  }

  void adjustInventoryStock(String name, double change) {
    if (!canManageProductStock) {
      logWarning(
        'Ajuste de recurso rechazado para ${currentRole?.id ?? 'ninguno'}.',
      );
      throw StateError(
        'Solo administración o inventario pueden ajustar existencias.',
      );
    }
    if (!change.isFinite || change == 0) {
      throw ArgumentError.value(change, 'change', 'El ajuste debe ser válido.');
    }
    final index = _inventory.indexWhere(
      (item) => item.name.trim().toLowerCase() == name.trim().toLowerCase(),
    );
    if (index < 0) {
      throw ArgumentError.value(name, 'name', 'El recurso no existe.');
    }
    final item = _inventory[index];
    final nextQuantity = item.quantity + change;
    if (nextQuantity < 0) {
      throw StateError('La existencia no puede ser menor que cero.');
    }
    _inventory[index] = item.copyWith(quantity: nextQuantity);
    logInfo(
      'Existencia de ${item.name} actualizada a $nextQuantity ${item.unit}.',
    );
    notifyListeners();
  }

  void addInventoryProduct({
    required String name,
    required String unit,
    required double quantity,
    required double minimum,
  }) {
    if (!canManageProductStock) {
      throw StateError(
        'Solo administración o inventario pueden agregar recursos.',
      );
    }
    final normalizedName = name.trim();
    if (normalizedName.isEmpty ||
        !['g', 'kg', 'ml', 'l'].contains(unit) ||
        !quantity.isFinite ||
        quantity < 0 ||
        !minimum.isFinite ||
        minimum < 0) {
      throw ArgumentError('Los datos del recurso no son válidos.');
    }
    if (_inventory.any(
      (item) => item.name.trim().toLowerCase() == normalizedName.toLowerCase(),
    )) {
      throw ArgumentError.value(
        name,
        'name',
        'Ya existe un recurso con ese nombre.',
      );
    }
    _inventory.add(
      InventoryProduct(
        name: normalizedName,
        unit: unit,
        quantity: quantity,
        minimum: minimum,
      ),
    );
    logInfo('Recurso $normalizedName agregado al inventario.');
    notifyListeners();
  }

  void addProductStock({
    required String name,
    required ProductStockCategory category,
    required int bottleVolumeMl,
    required int quantity,
    required int minimum,
  }) {
    if (!canManageProductStock) {
      logWarning(
        'Alta de existencia rechazada para ${currentRole?.id ?? 'ninguno'}.',
      );
      throw StateError(
        'Solo administración o inventario pueden agregar existencias.',
      );
    }
    final normalizedName = name.trim();
    if (normalizedName.isEmpty ||
        (bottleVolumeMl != 750 && bottleVolumeMl != 950) ||
        quantity < 0 ||
        minimum < 0) {
      throw ArgumentError('Los datos de la existencia no son válidos.');
    }
    if (_productStocks.any(
      (product) =>
          product.name.trim().toLowerCase() == normalizedName.toLowerCase(),
    )) {
      throw ArgumentError.value(
        name,
        'name',
        'Ya existe una existencia con ese nombre.',
      );
    }
    _productStocks.add(
      ProductStock(
        id: _newStockId(),
        name: normalizedName,
        category: category,
        unit: 'botellas',
        quantity: quantity,
        minimum: minimum,
        bottleVolumeMl: bottleVolumeMl,
      ),
    );
    logInfo(
      'Existencia de $normalizedName agregada con botella de '
      '$bottleVolumeMl ml.',
    );
    notifyListeners();
  }

  void addMenuProduct({
    required String name,
    required String description,
    required String categoryId,
    required double price,
    List<RecipeIngredient> recipe = const [],
  }) {
    _requireAdministrator('agregar productos al menú');
    _validateRecipe(recipe);
    final normalizedName = name.trim();
    if (normalizedName.isEmpty) {
      logWarning('Alta de producto rechazada: el nombre está vacío.');
      throw ArgumentError.value(name, 'name', 'El nombre es obligatorio.');
    }
    if (!price.isFinite || price <= 0) {
      logWarning('Alta de producto rechazada: precio inválido.');
      throw ArgumentError.value(
        price,
        'price',
        'El precio debe ser mayor que cero.',
      );
    }
    if (!categories.any((category) => category.id == categoryId)) {
      logWarning('Alta de producto rechazada: categoría $categoryId inválida.');
      throw ArgumentError.value(
        categoryId,
        'categoryId',
        'La categoría no existe.',
      );
    }

    final product = Product(
      id: _newProductId(),
      name: normalizedName,
      categoryId: categoryId,
      area: _areaForCategory(categoryId),
      price: price,
      isAvailable: true,
      description: description.trim(),
      recipe: List.unmodifiable(recipe),
    );
    _products.add(product);
    logInfo(
      'Producto ${product.id} agregado al menú en la categoría $categoryId.',
    );
    notifyListeners();
  }

  void updateMenuProduct({
    required String productId,
    required String name,
    required String description,
    required String categoryId,
    required double price,
    required List<RecipeIngredient> recipe,
  }) {
    _requireAdministrator('modificar productos del menú');
    _validateRecipe(recipe);
    final index = _products.indexWhere((product) => product.id == productId);
    if (index < 0) {
      logWarning('Modificación rechazada: producto $productId inexistente.');
      throw ArgumentError.value(
        productId,
        'productId',
        'El producto no existe.',
      );
    }
    final normalizedName = name.trim();
    if (normalizedName.isEmpty) {
      throw ArgumentError.value(name, 'name', 'El nombre es obligatorio.');
    }
    if (!price.isFinite || price <= 0) {
      throw ArgumentError.value(
        price,
        'price',
        'El precio debe ser mayor que cero.',
      );
    }
    if (!categories.any((category) => category.id == categoryId)) {
      throw ArgumentError.value(
        categoryId,
        'categoryId',
        'La categoría no existe.',
      );
    }
    _products[index] = Product(
      id: productId,
      name: normalizedName,
      description: description.trim(),
      categoryId: categoryId,
      area: _areaForCategory(categoryId),
      price: price,
      isAvailable: _products[index].isAvailable,
      recipe: List.unmodifiable(recipe),
    );
    logInfo('Producto $productId actualizado en el menú.');
    notifyListeners();
  }

  void _validateRecipe(List<RecipeIngredient> recipe) {
    for (final ingredient in recipe) {
      if (ingredient.name.trim().isEmpty ||
          !ingredient.quantity.isFinite ||
          ingredient.quantity <= 0) {
        throw ArgumentError(
          'Cada ingrediente requiere nombre y cantidad mayor que cero.',
        );
      }
    }
  }

  PreparationArea _areaForCategory(String categoryId) => switch (categoryId) {
    'food' ||
    'breakfast' ||
    'seafood' ||
    'specialties' ||
    'snacks' ||
    'extras' ||
    'desserts' ||
    'kids' => PreparationArea.kitchen,
    _ => PreparationArea.bar,
  };

  void removeMenuProduct(String productId) {
    _requireAdministrator('eliminar productos del menú');
    final index = _products.indexWhere((product) => product.id == productId);
    if (index < 0) {
      logWarning('Eliminación rechazada: producto $productId inexistente.');
      throw ArgumentError.value(
        productId,
        'productId',
        'El producto no existe.',
      );
    }
    _products.removeAt(index);
    logInfo('Producto $productId eliminado del menú.');
    notifyListeners();
  }

  void _requireAdministrator(String action) {
    if (currentRole == UserRole.admin) return;
    logWarning(
      'Acción de menú "$action" rechazada para ${currentRole?.id ?? 'ninguno'}.',
    );
    throw StateError('Solo el administrador puede $action.');
  }

  String _newProductId() {
    while (true) {
      final id = 'custom-product-${_nextProductNumber++}';
      if (!_products.any((product) => product.id == id)) return id;
    }
  }

  String _newStockId() {
    var number = 1;
    while (_productStocks.any(
      (product) => product.id == 'custom-stock-$number',
    )) {
      number++;
    }
    return 'custom-stock-$number';
  }

  void selectRole(UserRole role) {
    currentRole = role;
    logInfo('Perfil seleccionado: ${role.id}.');
    notifyListeners();
  }

  void signOut() {
    logInfo('Sesión de perfil cerrada.');
    currentRole = null;
    notifyListeners();
  }

  bool get canEditOrders =>
      currentRole == UserRole.waiter || currentRole == UserRole.admin;

  TableStatus statusFor(RestaurantTable table) {
    if (_closedTables.contains(table.id)) return TableStatus.free;
    if (_billRequested.contains(table.id)) return TableStatus.billRequested;
    final tableTickets = _tickets.where(
      (ticket) =>
          ticket.tableId == table.id &&
          !_paidTicketNumbers.contains(ticket.number),
    );
    final items = tableTickets.expand((ticket) => ticket.items).toList();
    if (items.isEmpty) {
      if (_openAccounts.contains(table.id)) return TableStatus.occupied;
      return table.initialStatus;
    }
    if (items.any(
      (item) =>
          item.status == ItemStatus.pending ||
          item.status == ItemStatus.preparing,
    )) {
      return TableStatus.preparing;
    }
    if (items.any((item) => item.status == ItemStatus.ready)) {
      return TableStatus.ready;
    }
    return TableStatus.occupied;
  }

  List<Ticket> ticketsForTable(int tableId) => _tickets
      .where(
        (ticket) =>
            ticket.tableId == tableId &&
            !_paidTicketNumbers.contains(ticket.number),
      )
      .toList();

  double amountDueForTable(int tableId) => _tickets
      .where(
        (ticket) =>
            ticket.tableId == tableId &&
            !_paidTicketNumbers.contains(ticket.number),
      )
      .fold<double>(0, (total, ticket) => total + ticket.total);

  List<Ticket> ticketsForArea(PreparationArea area) => _tickets
      .where(
        (ticket) =>
            !_paidTicketNumbers.contains(ticket.number) &&
            ticket.items.any(
              (item) =>
                  item.area == area && item.status != ItemStatus.delivered,
            ),
      )
      .map(
        (ticket) => ticket.copyWith(
          items: ticket.items
              .where(
                (item) =>
                    item.area == area && item.status != ItemStatus.delivered,
              )
              .toList(),
        ),
      )
      .toList();

  int? remainingServingsFor(Product product) {
    if (product.recipe.isEmpty) return null;
    var servings = double.infinity;
    for (final ingredient in product.recipe) {
      final available = _availableForIngredient(ingredient);
      if (available == null) return null;
      servings = servings < available / ingredient.quantity
          ? servings
          : available / ingredient.quantity;
    }
    return servings.isFinite ? servings.floor() : null;
  }

  void openAccount(int tableId) {
    if (!canEditOrders) {
      logWarning(
        'Apertura de mesa $tableId rechazada para ${currentRole?.id ?? 'ninguno'}.',
      );
      throw StateError('El perfil actual no puede abrir cuentas.');
    }
    if (!tables.any((table) => table.id == tableId)) {
      logWarning('Intento de abrir una mesa inexistente: $tableId.');
      throw ArgumentError.value(tableId, 'tableId', 'Mesa inexistente.');
    }
    _closedTables.remove(tableId);
    _openAccounts.add(tableId);
    logInfo('Cuenta abierta para la mesa $tableId.');
    notifyListeners();
  }

  bool isAccountOpen(RestaurantTable table) =>
      !_closedTables.contains(table.id) &&
      (_openAccounts.contains(table.id) ||
          table.initialStatus != TableStatus.free);

  Ticket sendOrder({
    required int tableId,
    required List<OrderDraftItem> draftItems,
  }) {
    if (!canEditOrders) {
      logWarning(
        'Envío de pedido rechazado para ${currentRole?.id ?? 'ninguno'}.',
      );
      throw StateError('El perfil actual no puede enviar pedidos.');
    }
    if (draftItems.isEmpty ||
        draftItems.any(
          (item) => item.quantity < 1 || !item.product.isAvailable,
        )) {
      logWarning('Comanda vacía o con productos/cantidades inválidas.');
      throw ArgumentError(
        'La comanda contiene productos o cantidades inválidas.',
      );
    }
    if (!tables.any((table) => table.id == tableId)) {
      logWarning('Envío de comanda a mesa inexistente: $tableId.');
      throw ArgumentError.value(tableId, 'tableId', 'Mesa inexistente.');
    }

    _consumeRecipeIngredients(draftItems);
    _openAccounts.add(tableId);
    _closedTables.remove(tableId);
    _billRequested.remove(tableId);
    final ticket = Ticket(
      number: _nextTicketNumber++,
      tableId: tableId,
      waiter: currentRole?.label ?? 'Mesero',
      createdAt: DateTime.now(),
      items: draftItems
          .map(
            (draft) => TicketItem(
              id: 'item-${_nextItemNumber++}',
              productId: draft.product.id,
              name: draft.product.name,
              categoryId: draft.product.categoryId,
              area: draft.product.area,
              quantity: draft.quantity,
              price: draft.product.price,
              note: draft.note,
              status: ItemStatus.pending,
            ),
          )
          .toList(),
    );
    _tickets.add(ticket);
    final areas = ticket.items
        .map((item) => item.area.label)
        .toSet()
        .join(', ');
    logInfo(
      'Comanda #${ticket.number} creada para mesa $tableId; '
      '${ticket.items.length} productos; áreas: $areas.',
    );
    notifyListeners();
    return ticket;
  }

  void updateItemStatus(String itemId, ItemStatus status) {
    final ticketIndex = _tickets.indexWhere(
      (ticket) => ticket.items.any((item) => item.id == itemId),
    );
    if (ticketIndex < 0) {
      logWarning('No se encontró el artículo de comanda $itemId.');
      throw ArgumentError.value(
        itemId,
        'itemId',
        'Producto de comanda inexistente.',
      );
    }
    final ticket = _tickets[ticketIndex];
    final item = ticket.items.firstWhere((item) => item.id == itemId);
    final isDelivery = status == ItemStatus.delivered;
    final allowedRole = isDelivery
        ? UserRole.waiter
        : item.area == PreparationArea.kitchen
        ? UserRole.chef
        : UserRole.bartender;
    if (currentRole != allowedRole && currentRole != UserRole.admin) {
      logWarning(
        'Cambio de estado rechazado para $itemId con perfil '
        '${currentRole?.id ?? 'ninguno'}.',
      );
      throw StateError('El perfil actual no puede actualizar esta comanda.');
    }
    final nextStatus = switch (item.status) {
      ItemStatus.pending => ItemStatus.preparing,
      ItemStatus.preparing => ItemStatus.ready,
      ItemStatus.ready => isDelivery ? ItemStatus.delivered : item.status,
      ItemStatus.delivered => item.status,
    };
    if (status != nextStatus) {
      logWarning(
        'Transición inválida para $itemId: ${item.status.name} -> ${status.name}.',
      );
      throw StateError('La comanda debe avanzar al siguiente estado.');
    }
    final updatedItems = ticket.items
        .map((item) => item.id == itemId ? item.copyWith(status: status) : item)
        .toList();
    _tickets[ticketIndex] = ticket.copyWith(items: updatedItems);
    logInfo('Artículo $itemId actualizado a ${status.name}.');
    notifyListeners();
  }

  void requestBill(int tableId) {
    if (!canEditOrders) {
      logWarning(
        'Solicitud de cuenta rechazada para ${currentRole?.id ?? 'ninguno'}.',
      );
      throw StateError('El perfil actual no puede solicitar cuentas.');
    }
    final index = tables.indexWhere((table) => table.id == tableId);
    if (index < 0) throw ArgumentError.value(tableId, 'tableId');
    final table = tables[index];
    if (statusFor(table) == TableStatus.free) {
      logWarning('Solicitud de cuenta rechazada; mesa $tableId está libre.');
      throw StateError('No se puede solicitar la cuenta de una mesa libre.');
    }
    _billRequested.add(tableId);
    logInfo('Cuenta solicitada para la mesa $tableId.');
    notifyListeners();
  }

  void closeAccount(int tableId) {
    if (!canEditOrders) {
      logWarning(
        'Cierre de cuenta rechazado para ${currentRole?.id ?? 'ninguno'}.',
      );
      throw StateError('El perfil actual no puede cerrar cuentas.');
    }
    _requireTable(tableId);
    if (amountDueForTable(tableId) > 0) {
      logWarning(
        'Cierre de mesa $tableId rechazado: la cuenta tiene saldo pendiente.',
      );
      throw StateError('Debe registrar el pago antes de liberar la mesa.');
    }
    _markAccountClosed(tableId);
    logInfo('Mesa $tableId liberada sin saldo pendiente.');
    notifyListeners();
  }

  void registerPaymentAndCloseAccount({
    required int tableId,
    required List<PaymentAllocation> allocations,
  }) {
    if (!canEditOrders) {
      logWarning(
        'Registro de pago rechazado para ${currentRole?.id ?? 'ninguno'}.',
      );
      throw StateError('El perfil actual no puede registrar pagos.');
    }
    _requireTable(tableId);
    final totalDue = amountDueForTable(tableId);
    if (totalDue <= 0) {
      logWarning('Pago rechazado para mesa $tableId: no hay saldo pendiente.');
      throw StateError('La mesa no tiene saldo pendiente.');
    }
    if (allocations.isEmpty) {
      logWarning('Pago rechazado para mesa $tableId: no hay métodos de pago.');
      throw ArgumentError.value(
        allocations,
        'allocations',
        'Debe especificar al menos un método de pago.',
      );
    }

    final methods = <PaymentMethod>{};
    var paidAmount = 0.0;
    for (final allocation in allocations) {
      if (allocation.method == PaymentMethod.mixed ||
          !allocation.amount.isFinite ||
          allocation.amount <= 0 ||
          !methods.add(allocation.method)) {
        logWarning('Pago rechazado para mesa $tableId: distribución inválida.');
        throw ArgumentError.value(
          allocation,
          'allocations',
          'Los métodos y montos del pago deben ser válidos y únicos.',
        );
      }
      paidAmount += allocation.amount;
    }
    if ((paidAmount - totalDue).abs() >= 0.01) {
      logWarning(
        'Pago rechazado para mesa $tableId: '
        'recibido $paidAmount de $totalDue.',
      );
      throw StateError('La suma de los pagos debe coincidir con el total.');
    }

    _payments.add(
      PaymentRecord(
        tableId: tableId,
        total: totalDue,
        paidAt: DateTime.now(),
        allocations: List.unmodifiable(allocations),
        soldItems: _soldItemsForTable(tableId),
      ),
    );
    _markAccountClosed(tableId);
    logInfo(
      'Pago de ${totalDue.toStringAsFixed(2)} acreditado para mesa $tableId '
      '(${methods.map((method) => method.label).join(', ')}).',
    );
    notifyListeners();
  }

  List<SoldProduct> _soldItemsForTable(int tableId) {
    final quantities = <String, SoldProduct>{};
    for (final ticket in _tickets.where(
      (ticket) =>
          ticket.tableId == tableId &&
          !_paidTicketNumbers.contains(ticket.number),
    )) {
      for (final item in ticket.items) {
        final previous = quantities[item.productId];
        quantities[item.productId] = SoldProduct(
          productId: item.productId,
          name: item.name,
          quantity: (previous?.quantity ?? 0) + item.quantity,
        );
      }
    }
    return List.unmodifiable(quantities.values);
  }

  void _consumeRecipeIngredients(List<OrderDraftItem> draftItems) {
    final amounts = <String, (RecipeIngredient, double)>{};
    for (final draft in draftItems) {
      for (final ingredient in draft.product.recipe) {
        if (ingredient.name.trim().isEmpty ||
            !ingredient.quantity.isFinite ||
            ingredient.quantity <= 0) {
          throw StateError('La receta de ${draft.product.name} es inválida.');
        }
        final key =
            '${ingredient.name.trim().toLowerCase()}|${ingredient.unit.name}';
        final previous = amounts[key];
        amounts[key] = (
          ingredient,
          (previous?.$2 ?? 0) + ingredient.quantity * draft.quantity,
        );
      }
    }

    final resolved = <(RecipeIngredient, double, int?, int?)>[];
    for (final entry in amounts.values) {
      final ingredient = entry.$1;
      final stock = _findIngredientStock(ingredient);
      if (stock == null) {
        logWarning(
          'Consumo rechazado: no existe inventario para ${ingredient.name}.',
        );
        throw StateError(
          'Agrega "${ingredient.name}" al inventario para registrar esta receta.',
        );
      }
      if (stock.$3 + 0.000001 < entry.$2) {
        logWarning(
          'Consumo rechazado: inventario insuficiente de ${ingredient.name}.',
        );
        throw StateError('Existencia insuficiente de ${ingredient.name}.');
      }
      resolved.add((ingredient, entry.$2, stock.$1, stock.$2));
    }

    for (final entry in resolved) {
      final ingredient = entry.$1;
      final amount = entry.$2;
      if (entry.$3 != null) {
        final index = entry.$3!;
        final resource = _inventory[index];
        final conversion = _inventoryUnitConversion(
          resource.unit,
          ingredient.unit,
        );
        _inventory[index] = resource.copyWith(
          quantity: (resource.quantity - amount / conversion)
              .clamp(0, double.infinity)
              .toDouble(),
        );
      } else {
        final index = entry.$4!;
        final resource = _productStocks[index];
        final totalMl = (resource.totalMilliliters - amount)
            .clamp(0, double.infinity)
            .toDouble();
        final sealedBottles = (totalMl / resource.bottleVolumeMl).floor();
        _productStocks[index] = resource.copyWith(
          quantity: sealedBottles,
          openBottleMl: totalMl - sealedBottles * resource.bottleVolumeMl,
        );
      }
    }
  }

  double? _availableForIngredient(RecipeIngredient ingredient) {
    final stock = _findIngredientStock(ingredient);
    return stock?.$3;
  }

  (int?, int?, double)? _findIngredientStock(RecipeIngredient ingredient) {
    final normalizedName = ingredient.name.trim().toLowerCase();
    final inventoryIndex = _inventory.indexWhere(
      (item) => item.name.trim().toLowerCase() == normalizedName,
    );
    if (inventoryIndex >= 0) {
      final resource = _inventory[inventoryIndex];
      final conversion = _inventoryUnitConversionOrNull(
        resource.unit,
        ingredient.unit,
      );
      if (conversion != null) {
        return (inventoryIndex, null, resource.quantity * conversion);
      }
    }
    if (ingredient.unit == RecipeUnit.milliliters) {
      final stockIndex = _productStocks.indexWhere(
        (item) => item.name.trim().toLowerCase() == normalizedName,
      );
      if (stockIndex >= 0) {
        return (null, stockIndex, _productStocks[stockIndex].totalMilliliters);
      }
    }
    return null;
  }

  double _inventoryUnitConversion(String unit, RecipeUnit recipeUnit) =>
      _inventoryUnitConversionOrNull(unit, recipeUnit)!;

  double? _inventoryUnitConversionOrNull(String unit, RecipeUnit recipeUnit) {
    final normalizedUnit = unit.toLowerCase().trim();
    return switch ((recipeUnit, normalizedUnit)) {
      (RecipeUnit.grams, 'g') => 1,
      (RecipeUnit.grams, 'kg') => 1000,
      (RecipeUnit.milliliters, 'ml') => 1,
      (RecipeUnit.milliliters, 'l') => 1000,
      _ => null,
    };
  }

  void _requireTable(int tableId) {
    if (tables.any((table) => table.id == tableId)) return;
    logWarning('Operación rechazada: mesa $tableId inexistente.');
    throw ArgumentError.value(tableId, 'tableId', 'Mesa inexistente.');
  }

  void _markAccountClosed(int tableId) {
    _openAccounts.remove(tableId);
    _billRequested.remove(tableId);
    _closedTables.add(tableId);
    for (var ticketIndex = 0; ticketIndex < _tickets.length; ticketIndex++) {
      final ticket = _tickets[ticketIndex];
      if (ticket.tableId != tableId) continue;
      _paidTicketNumbers.add(ticket.number);
      _tickets[ticketIndex] = ticket.copyWith(
        items: ticket.items
            .map((item) => item.copyWith(status: ItemStatus.delivered))
            .toList(),
      );
    }
  }

  final Set<int> _billRequested = {};

  bool isBillRequested(int tableId) => _billRequested.contains(tableId);
}
