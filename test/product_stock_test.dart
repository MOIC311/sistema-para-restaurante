import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restaurant_app/app.dart';
import 'package:restaurant_app/controllers/restaurant_controller.dart';
import 'package:restaurant_app/data/mock/restaurant_repository.dart';
import 'package:restaurant_app/models/restaurant_models.dart';
import 'package:restaurant_app/screens/inventory_screen.dart';
import 'package:restaurant_app/screens/product_stock_screen.dart';
import 'package:restaurant_app/screens/welcome/role_badge.dart';
import 'package:sizer/sizer.dart';

void main() {
  testWidgets('admin inicia inventario limpio y agrega una bebida real', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const RestaurantApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byType(RoleBadge).at(1));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Ingresar'));
    await tester.tap(find.text('Ingresar'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byType(ActionChip).first);
    await tester.tap(find.byType(ActionChip).first);
    await tester.pumpAndSettle();

    expect(
      find.text(
        'No hay bebidas registradas en inventario. Agrega las existencias '
        'reales para empezar el conteo.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('add-product-stock')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('stock-name')),
      'Cerveza XX lager',
    );
    await tester.enterText(find.byKey(const Key('stock-quantity')), '8');
    await tester.enterText(find.byKey(const Key('stock-minimum')), '3');
    await tester.tap(find.text('Agregar').last);
    await tester.pumpAndSettle();

    expect(find.text('Cerveza XX lager'), findsOneWidget);
    expect(find.text('8 botellas · mínimo 3'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'agrupa el conteo por categoría y ajusta unidades desde la vista',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final controller = RestaurantController(
        const RestaurantData(
          roles: UserRole.values,
          tables: [],
          categories: [],
          products: [],
          inventory: [],
          productStocks: [
            ProductStock(
              id: 'beer-lager',
              name: 'Cerveza lager',
              category: ProductStockCategory.beers,
              unit: 'botellas',
              quantity: 42,
              minimum: 24,
            ),
            ProductStock(
              id: 'soda-cola',
              name: 'Refresco de cola',
              category: ProductStockCategory.softDrinks,
              unit: 'botellas',
              quantity: 32,
              minimum: 16,
            ),
          ],
        ),
      );
      controller.selectRole(UserRole.admin);
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        Sizer(
          builder: (context, orientation, deviceType) => MaterialApp(
            home: AnimatedBuilder(
              animation: controller,
              builder: (context, _) =>
                  Scaffold(body: ProductStockScreen(controller: controller)),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Cervezas'), findsOneWidget);
      expect(find.text('Refrescos'), findsOneWidget);
      expect(find.text('74 botellas'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey('product-stock-increase-beer-lager')),
      );
      await tester.pumpAndSettle();
      expect(find.text('75 botellas'), findsOneWidget);
      expect(find.text('43 botellas · mínimo 24'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey('product-stock-decrease-beer-lager')),
      );
      await tester.pumpAndSettle();
      expect(find.text('74 botellas'), findsOneWidget);
      expect(find.text('42 botellas · mínimo 24'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('stock-count-input-beer-lager')),
        '17',
      );
      await tester.tap(
        find.byKey(const ValueKey('stock-count-save-beer-lager')),
      );
      await tester.pumpAndSettle();
      expect(find.text('17 botellas'), findsOneWidget);
      expect(find.text('17 botellas · mínimo 24'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('permite escribir el conteo decimal de un recurso', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = RestaurantController(
      const RestaurantData(
        roles: UserRole.values,
        tables: [],
        categories: [],
        products: [],
        inventory: [
          InventoryProduct(name: 'Azúcar', unit: 'kg', quantity: 8, minimum: 2),
        ],
        productStocks: [],
      ),
    );
    controller.selectRole(UserRole.admin);
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      Sizer(
        builder: (context, orientation, deviceType) => MaterialApp(
          home: AnimatedBuilder(
            animation: controller,
            builder: (context, _) =>
                Scaffold(body: InventoryScreen(controller: controller)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('stock-count-input-Azúcar')),
      '12.5',
    );
    await tester.tap(find.byKey(const ValueKey('stock-count-save-Azúcar')));
    await tester.pumpAndSettle();

    expect(controller.inventory.single.quantity, 12.5);
    expect(tester.takeException(), isNull);
  });
}
