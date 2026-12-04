import '../soporte/escenario.dart';

void main() {
  // CP-135. El cliente visualiza Venta #31, importes e historial propio; no tiene el botón Registrar abono del personal.
  testWidgets(
    'HU-8.3 Consultar mis compras con pago pendiente | CP-135: El cliente visualiza Venta #31, importes e historial propio',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      await e.montar(tester, const PagosPage(), rol: 'CLIENTE');
      expect(find.text('Venta #31'), findsOneWidget);
      await pulsar(tester, 'Venta #31');
      expect(find.text('Historial de pagos'), findsOneWidget);
      expect(find.textContaining('Saldo \$34.00'), findsWidgets);
      expect(find.text('Registrar abono'), findsNothing);
    },
  );
}
