import 'package:flutter_test/flutter_test.dart';
import 'package:restaurant_app/controllers/restaurant_controller.dart';
import 'package:restaurant_app/data/mock/restaurant_repository.dart';
import 'package:restaurant_app/models/restaurant_models.dart';

void main() {
  test(
    'el administrador mantiene el catálogo de menú en una lista dinámica',
    () {
      final controller = RestaurantController(
        const RestaurantData(
          roles: UserRole.values,
          tables: [],
          categories: [
            MenuCategory(id: 'food', name: 'Comida'),
            MenuCategory(id: 'soft-drinks', name: 'Sin alcohol'),
          ],
          products: [],
          inventory: [],
          productStocks: [],
        ),
      );
      addTearDown(controller.dispose);
      controller.selectRole(UserRole.admin);

      controller.addMenuProduct(
        name: '  Sopa del día  ',
        description: 'Sopa de temporada',
        categoryId: 'food',
        price: 89,
      );

      final addedProduct = controller.products.single;
      expect(addedProduct.name, 'Sopa del día');
      expect(addedProduct.area, PreparationArea.kitchen);
      expect(addedProduct.categoryId, 'food');

      controller.updateMenuProduct(
        productId: addedProduct.id,
        name: addedProduct.name,
        description: addedProduct.description,
        categoryId: addedProduct.categoryId,
        price: 99,
        recipe: const [
          RecipeIngredient(
            name: 'Carne de res',
            quantity: 150,
            unit: RecipeUnit.grams,
          ),
        ],
      );
      expect(controller.products.first.price, 99);
      expect(controller.products.first.recipe.single.quantity, 150);

      controller.addMenuProduct(
        name: 'Limonada',
        description: '',
        categoryId: 'soft-drinks',
        price: 50,
      );
      final drink = controller.products.last;
      expect(drink.area, PreparationArea.bar);

      controller.removeMenuProduct(addedProduct.id);
      controller.removeMenuProduct(drink.id);
      expect(controller.products, isEmpty);
    },
  );

  test('solo el administrador puede modificar productos del menú', () {
    final controller = RestaurantController(
      const RestaurantData(
        roles: UserRole.values,
        tables: [],
        categories: [MenuCategory(id: 'food', name: 'Comida')],
        products: [],
        inventory: [],
        productStocks: [],
      ),
    );
    addTearDown(controller.dispose);
    controller.selectRole(UserRole.waiter);

    expect(
      () => controller.addMenuProduct(
        name: 'Hamburguesa',
        description: '',
        categoryId: 'food',
        price: 120,
      ),
      throwsStateError,
    );
  });

  test(
    'admin e inventario ajustan stock y nunca permiten cantidades negativas',
    () {
      const lager = ProductStock(
        id: 'beer-lager',
        name: 'Cerveza lager',
        category: ProductStockCategory.beers,
        unit: 'botellas',
        quantity: 1,
        minimum: 2,
      );
      final controller = RestaurantController(
        const RestaurantData(
          roles: UserRole.values,
          tables: [],
          categories: [],
          products: [],
          inventory: [],
          productStocks: [lager],
        ),
      );
      addTearDown(controller.dispose);

      controller.selectRole(UserRole.waiter);
      expect(
        () => controller.adjustProductStock(lager.id, 1),
        throwsStateError,
      );

      controller.selectRole(UserRole.admin);
      controller.adjustProductStock(lager.id, 2);
      expect(controller.productStocks.single.quantity, 3);
      expect(
        () => controller.adjustProductStock(lager.id, -4),
        throwsStateError,
      );
      expect(controller.productStocks.single.quantity, 3);

      controller.selectRole(UserRole.inventory);
      controller.adjustProductStock(lager.id, -1);
      expect(controller.productStocks.single.quantity, 2);
    },
  );

  test('separa comandas por área y protege la actualización de estados', () {
    const table = RestaurantTable(id: 8, initialStatus: TableStatus.free);
    const burger = Product(
      id: 'burger',
      name: 'Hamburguesa clásica',
      categoryId: 'food',
      area: PreparationArea.kitchen,
      price: 150,
      isAvailable: true,
    );
    const lemonade = Product(
      id: 'lemonade',
      name: 'Limonada',
      categoryId: 'drinks',
      area: PreparationArea.bar,
      price: 55,
      isAvailable: true,
    );
    final controller = RestaurantController(
      RestaurantData(
        roles: UserRole.values,
        tables: [table],
        categories: const [],
        products: const [burger, lemonade],
        inventory: const [],
        productStocks: const [],
      ),
    );
    addTearDown(controller.dispose);

    controller.selectRole(UserRole.waiter);
    final ticket = controller.sendOrder(
      tableId: table.id,
      draftItems: const [
        OrderDraftItem(product: burger, quantity: 2),
        OrderDraftItem(product: lemonade, quantity: 1),
      ],
    );

    expect(controller.statusFor(table), TableStatus.preparing);
    expect(controller.ticketsForArea(PreparationArea.kitchen).single.items, [
      ticket.items.first,
    ]);
    expect(controller.ticketsForArea(PreparationArea.bar).single.items, [
      ticket.items.last,
    ]);
    expect(
      () => controller.updateItemStatus(
        ticket.items.first.id,
        ItemStatus.preparing,
      ),
      throwsStateError,
    );

    controller.selectRole(UserRole.chef);
    controller.updateItemStatus(ticket.items.first.id, ItemStatus.preparing);
    controller.updateItemStatus(ticket.items.first.id, ItemStatus.ready);
    controller.selectRole(UserRole.bartender);
    controller.updateItemStatus(ticket.items.last.id, ItemStatus.preparing);
    controller.updateItemStatus(ticket.items.last.id, ItemStatus.ready);
    expect(controller.statusFor(table), TableStatus.ready);

    controller.selectRole(UserRole.waiter);
    expect(controller.amountDueForTable(table.id), 355);
    expect(() => controller.closeAccount(table.id), throwsStateError);
    expect(controller.statusFor(table), TableStatus.ready);
    controller.registerPaymentAndCloseAccount(
      tableId: table.id,
      allocations: const [
        PaymentAllocation(method: PaymentMethod.cash, amount: 355),
      ],
    );
    expect(controller.statusFor(table), TableStatus.free);
    expect(
      controller.paymentsForTable(table.id).single.method,
      PaymentMethod.cash,
    );
    expect(
      controller.tickets.single.items,
      everyElement(
        predicate<TicketItem>((item) => item.status == ItemStatus.delivered),
      ),
    );
    expect(controller.ticketsForTable(table.id), isEmpty);
  });

  test('consume recetas, calcula existencias y reporta ventas por pago', () {
    const table = RestaurantTable(id: 3, initialStatus: TableStatus.free);
    const stock = ProductStock(
      id: 'tequila',
      name: 'Tequila reposado',
      category: ProductStockCategory.other,
      unit: 'botellas',
      quantity: 1,
      minimum: 1,
      bottleVolumeMl: 950,
    );
    final controller = RestaurantController(
      const RestaurantData(
        roles: UserRole.values,
        tables: [table],
        categories: [MenuCategory(id: 'food', name: 'Comida')],
        products: [],
        inventory: [
          InventoryProduct(
            name: 'Carne de res',
            unit: 'kg',
            quantity: 1,
            minimum: 0.2,
          ),
        ],
        productStocks: [stock],
      ),
    );
    addTearDown(controller.dispose);
    controller.selectRole(UserRole.admin);
    controller.addMenuProduct(
      name: 'Especial de la casa',
      description: '',
      categoryId: 'food',
      price: 100,
      recipe: const [
        RecipeIngredient(
          name: 'Carne de res',
          quantity: 250,
          unit: RecipeUnit.grams,
        ),
        RecipeIngredient(
          name: 'Tequila reposado',
          quantity: 60,
          unit: RecipeUnit.milliliters,
        ),
      ],
    );
    final product = controller.products.single;
    expect(product.area, PreparationArea.kitchen);
    expect(controller.remainingServingsFor(product), 4);

    controller.selectRole(UserRole.waiter);
    final ticket = controller.sendOrder(
      tableId: table.id,
      draftItems: [OrderDraftItem(product: product, quantity: 2)],
    );
    expect(controller.inventory.single.quantity, 0.5);
    expect(controller.productStocks.single.openBottleMl, 830);
    expect(controller.remainingServingsFor(product), 2);

    expect(
      () => controller.sendOrder(
        tableId: table.id,
        draftItems: [OrderDraftItem(product: product, quantity: 3)],
      ),
      throwsStateError,
    );
    expect(controller.inventory.single.quantity, 0.5);
    expect(controller.tickets, hasLength(1));

    controller.selectRole(UserRole.chef);
    controller.updateItemStatus(ticket.items.single.id, ItemStatus.preparing);
    controller.updateItemStatus(ticket.items.single.id, ItemStatus.ready);
    controller.selectRole(UserRole.waiter);
    controller.updateItemStatus(ticket.items.single.id, ItemStatus.delivered);
    expect(controller.amountDueForTable(table.id), 200);
    controller.registerPaymentAndCloseAccount(
      tableId: table.id,
      allocations: const [
        PaymentAllocation(method: PaymentMethod.cash, amount: 100),
        PaymentAllocation(method: PaymentMethod.transfer, amount: 100),
      ],
    );

    expect(controller.salesToday, 200);
    expect(controller.soldProductsToday[product.id], 2);
    expect(controller.salesByMethodToday[PaymentMethod.cash], 100);
    expect(controller.salesByMethodToday[PaymentMethod.transfer], 100);
    expect(controller.ticketsForTable(table.id), isEmpty);
  });
}
