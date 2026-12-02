import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restaurant_app/app.dart';

void main() {
  testWidgets('mesero completa el flujo en pantallas compacta y amplia', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const RestaurantApp());
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Ingresar'));
    await tester.tap(find.text('Ingresar'));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Mesa 01'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Mesa 01'));
    await tester.pumpAndSettle();
    expect(find.text('Pedido · Mesa 01'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    tester.view.physicalSize = const Size(1400, 900);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Mesa 08'), 300);
    expect(find.text('Mesa 08'), findsOneWidget);
    await tester.tap(find.text('Mesa 08'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Desayuno de la sierra').first);
    await tester.pump();
    await tester.dragUntilVisible(
      find.text('Cocteles'),
      find.byType(ListView).first,
      const Offset(-250, 0),
    );
    await tester.tap(find.text('Cocteles'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chelada').first);
    await tester.pump();
    await tester.tap(find.text('Enviar comanda'));
    await tester.pumpAndSettle();

    expect(find.text('Comanda enviada'), findsOneWidget);
    expect(find.text('Comanda #1042 · Mesa 08'), findsOneWidget);
    expect(find.text('Cocina'), findsOneWidget);
    expect(find.text('Barra'), findsOneWidget);

    await tester.tap(find.text('Aceptar'));
    await tester.pumpAndSettle();
    expect(find.text('En preparación'), findsWidgets);

    await tester.tap(find.text('Pedidos'));
    await tester.pumpAndSettle();
    expect(find.text('Pedidos de clientes'), findsOneWidget);
    expect(find.text('Comanda #1042 · Mesa 08'), findsOneWidget);
    await tester.tap(find.text('Mesas'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Mesa 08'));
    await tester.tap(find.text('Mesa 08'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cerrar cuenta y liberar mesa'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();

    expect(find.text('Cobro · Mesa 08'), findsOneWidget);
    expect(find.text('\$220.00'), findsOneWidget);
    await tester.tap(find.text('Tarjeta'));
    await tester.tap(find.text('Confirmar pago recibido'));
    await tester.pumpAndSettle();
    expect(find.text('Pago acreditado'), findsOneWidget);
    await tester.tap(find.text('Volver a mesas'));
    await tester.pumpAndSettle();
    expect(find.text('Cobro · Mesa 08'), findsNothing);
    expect(find.text('Mesa 08'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
