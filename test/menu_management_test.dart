import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restaurant_app/app.dart';
import 'package:restaurant_app/controllers/restaurant_controller.dart';
import 'package:restaurant_app/data/mock/restaurant_repository.dart';
import 'package:restaurant_app/models/restaurant_models.dart';
import 'package:restaurant_app/screens/menu_management_screen.dart';
import 'package:restaurant_app/screens/welcome/role_badge.dart';
import 'package:restaurant_app/shared/app_fonts.dart';
import 'package:sizer/sizer.dart';

void main() {
  testWidgets('los perfiles de bienvenida aprovechan el espacio del teléfono', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const RestaurantApp());
    await tester.pumpAndSettle();

    expect(find.byType(DropdownButtonFormField<UserRole>), findsNothing);
    expect(find.text('Mesas y pedidos'), findsOneWidget);
    expect(find.text('Panel de operación'), findsOneWidget);
    expect(find.text('Conteos y existencias'), findsOneWidget);
    expect(find.text('Comandas de cocina'), findsOneWidget);
    expect(find.text('Comandas de barra'), findsOneWidget);
    final appTheme = Theme.of(tester.element(find.text('LA LLAVE')));
    expect(appTheme.textTheme.bodyMedium?.fontSize, greaterThanOrEqualTo(16));
    expect(appTheme.textTheme.bodySmall?.fontSize, greaterThanOrEqualTo(14));
    expect(
      tester.widget<Text>(find.text('LA LLAVE')).style?.fontFamily,
      AppFonts.montserrat,
    );
    expect(
      tester
          .widget<Text>(
            find.text('Sistema de operación para bar y restaurante'),
          )
          .style
          ?.fontFamily,
      AppFonts.raleway,
    );
    final badgeSize = tester.getSize(find.byType(RoleBadge).first);
    expect(badgeSize.width, greaterThanOrEqualTo(76));
    expect(badgeSize.height, greaterThanOrEqualTo(76));
    final promptTop = tester
        .getTopLeft(find.text('Selecciona tu perfil para continuar'))
        .dy;
    final iconsTop = tester.getTopLeft(find.byType(RoleBadge).first).dy;
    final descriptionTop = tester.getTopLeft(find.text('Mesas y pedidos')).dy;
    expect(promptTop, lessThan(iconsTop));
    expect(iconsTop, lessThan(descriptionTop));
    await tester.tap(find.byType(RoleBadge).at(1));
    await tester.pumpAndSettle();
    expect(find.text('Mesas y pedidos'), findsOneWidget);
    await tester.ensureVisible(find.text('Ingresar'));
    await tester.tap(find.text('Ingresar'));
    await tester.pumpAndSettle();
    expect(find.text('Panel de operación'), findsOneWidget);
    await tester.tap(find.text('Reportes'));
    await tester.pumpAndSettle();
    expect(find.text('Ventas del día'), findsOneWidget);
    expect(find.text('Productos vendidos y existencia'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('el administrador agrega y elimina productos de la carta', (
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
        categories: [
          MenuCategory(id: 'food', name: 'Comida'),
          MenuCategory(id: 'soft-drinks', name: 'Sin alcohol'),
        ],
        products: [],
        inventory: [],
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
                Scaffold(body: MenuManagementScreen(controller: controller)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Agregar producto'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('menu-product-name')),
      'Sopa del día',
    );
    await tester.enterText(
      find.byKey(const Key('menu-product-description')),
      'Sopa de temporada',
    );
    await tester.enterText(find.byKey(const Key('menu-product-price')), '89');
    await tester.tap(find.text('Agregar').last);
    await tester.pumpAndSettle();

    expect(find.text('Sopa del día'), findsOneWidget);
    await tester.ensureVisible(
      find.byKey(const ValueKey('delete-custom-product-1')),
    );
    await tester.tap(find.byKey(const ValueKey('delete-custom-product-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eliminar').last);
    await tester.pumpAndSettle();

    expect(find.text('Sopa del día'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
