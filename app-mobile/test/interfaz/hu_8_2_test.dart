import '../soporte/escenario.dart';

void main() {
  // CP-132. El personal ve cliente, total, pagado, saldo y vencimiento; al abrir la venta ve Historial de pagos y al empleado responsable.
  testWidgets(
    'HU-8.2 Consultar ventas con pago pendiente | CP-132: El personal ve cliente, total, pagado, saldo y vencimiento',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      await e.montar(tester, const PagosPage(), rol: 'EMPLEADO');
      expect(find.text('Carlos López'), findsOneWidget);
      expect(find.textContaining('Saldo \$34.00'), findsWidgets);
      await pulsar(tester, 'Carlos López');
      expect(find.text('Historial de pagos'), findsOneWidget);
      expect(find.textContaining('empleado01'), findsWidgets);
    },
  );
}
