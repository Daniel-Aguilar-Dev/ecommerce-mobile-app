import '../soporte/escenario.dart';

void main() {
  // CP-123. Activar crédito muestra cliente, fecha y opción de recibir monto inicial.
  testWidgets(
    'HU-7.4 Registrar venta a crédito | CP-123: Crédito muestra cliente, fecha y opción de monto inicial',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      await e.montar(tester, const VentasPage(), rol: 'EMPLEADO');
      await escanearParaVenta(tester);
      await pulsar(tester, 'Continuar al pago');
      await tester.tap(find.text('Se realizará venta a crédito'));
      await asentar(tester);
      expect(find.text('Cliente que solicita la venta *'), findsOneWidget);
      expect(find.textContaining('Fecha'), findsWidgets);
      expect(find.text('Se recibe un monto inicial'), findsOneWidget);
      await pulsar(tester, 'Se recibe un monto inicial');
      expect(find.text('Monto inicial'), findsWidgets);
    },
  );
}
