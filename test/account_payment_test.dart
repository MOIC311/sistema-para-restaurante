import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restaurant_app/controllers/restaurant_controller.dart';
import 'package:restaurant_app/data/mock/restaurant_repository.dart';
import 'package:restaurant_app/models/restaurant_models.dart';
import 'package:restaurant_app/screens/account_payment_screen.dart';
import 'package:sizer/sizer.dart';

void main() {
  testWidgets('consolida comandas, registra un pago mixto y vuelve a mesas', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const table = RestaurantTable(id: 1, initialStatus: TableStatus.free);
    const beer = Product(
      id: 'beer',
      name: 'Cerveza',
      categoryId: 'beer',
      area: PreparationArea.bar,
      price: 65,
      isAvailable: true,
    );
    const soda = Product(
      id: 'soda',
      name: 'Refresco',
      categoryId: 'soft-drinks',
      area: PreparationArea.bar,
      price: 45,
      isAvailable: true,
    );
    final controller = RestaurantController(
      const RestaurantData(
        roles: UserRole.values,
        tables: [table],
        categories: [],
        products: [],
        inventory: [],
        productStocks: [],
      ),
    );
    controller.selectRole(UserRole.waiter);
    controller.openAccount(table.id);
    controller.sendOrder(
      tableId: table.id,
      draftItems: const [OrderDraftItem(product: beer, quantity: 2)],
    );
    controller.sendOrder(
      tableId: table.id,
      draftItems: const [
        OrderDraftItem(product: beer, quantity: 1),
        OrderDraftItem(product: soda, quantity: 1),
      ],
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      Sizer(
        builder: (context, orientation, deviceType) => MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => AccountPaymentScreen(
                          controller: controller,
                          table: table,
                        ),
                      ),
                    );
                  },
                  child: const Text('Mesas'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Mesas'));
    await tester.pumpAndSettle();

    expect(find.text('2 comandas'), findsOneWidget);
    expect(find.text('Cerveza'), findsOneWidget);
    expect(find.text('3 × \$65.00'), findsOneWidget);
    expect(find.text('\$240.00'), findsOneWidget);

    expect(find.byKey(const ValueKey('confirm-payment')), findsOneWidget);
    await tester.tap(find.text('Mixto'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('mixed-payment-cash')),
      '100',
    );
    await tester.enterText(
      find.byKey(const ValueKey('mixed-payment-card')),
      '139',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('confirm-payment')), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.byKey(const ValueKey('confirm-payment')))
          .onPressed,
      isNull,
    );
    await tester.enterText(
      find.byKey(const ValueKey('mixed-payment-card')),
      '140',
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('confirm-payment')));
    await tester.tap(find.byKey(const ValueKey('confirm-payment')));
    await tester.pumpAndSettle();

    final payment = controller.paymentsForTable(table.id).single;
    expect(payment.total, 240);
    expect(payment.method, PaymentMethod.mixed);
    expect(controller.statusFor(table), TableStatus.free);
    expect(find.text('Pago acreditado'), findsOneWidget);

    await tester.tap(find.text('Volver a mesas'));
    await tester.pumpAndSettle();
    expect(find.text('Mesas'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
