import '../soporte/escenario.dart';

void main() {
  // CP-123. En el paso de pago, activar venta a crédito muestra selector de cliente, fecha estimada y monto pendiente.
  testWidgets(
    'HU-7.4 Registrar venta a crédito | CP-123: En el paso de pago, activar venta a crédito muestra selector de cliente, fecha estimada y monto pendiente',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      await e.montar(tester, const VentasPage(), rol: 'EMPLEADO');
      await tester.tap(find.byTooltip('Agregar al carrito').first);
      await asentar(tester);
      await pulsar(tester, 'Continuar al pago');
      await tester.tap(find.text('Se realizará venta a crédito'));
      await asentar(tester);
      expect(find.text('Cliente que solicita la venta *'), findsOneWidget);
      expect(find.textContaining('Fecha'), findsWidgets);
      expect(find.textContaining('pendiente'), findsWidgets);
    },
  );
}
