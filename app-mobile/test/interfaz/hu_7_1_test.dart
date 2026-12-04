import '../soporte/escenario.dart';

void main() {
  // CP-114. Registrar venta muestra productos; al agregar una unidad y continuar al pago ofrece Efectivo, Tarjeta y Transferencia y el total correspondiente.
  testWidgets(
    'HU-7.1 Registrar venta presencial | CP-114: Registrar venta muestra productos',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      await e.montar(tester, const VentasPage(), rol: 'EMPLEADO');
      await tester.tap(find.byTooltip('Agregar al carrito').first);
      await asentar(tester);
      await pulsar(tester, 'Continuar al pago');
      for (final metodo in ['Efectivo', 'Tarjeta', 'Transferencia']) {
        expect(find.text(metodo), findsWidgets);
      }
      expect(find.textContaining('22.00'), findsWidgets);
    },
  );
}
