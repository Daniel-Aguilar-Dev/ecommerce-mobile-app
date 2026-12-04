import '../soporte/escenario.dart';

void main() {
  // CP-129. Liquidar saldo completo desde Pagos permite guardar el abono y vuelve a cargar la lista, que deja de mostrar la venta ya pagada.
  testWidgets(
    'HU-8.1 Actualizar una venta pendiente a Pagada | CP-129: Liquidar saldo completo desde Pagos permite guardar el abono y vuelve a cargar la lista, que deja de mostrar la venta ya pagada',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      e.ok('POST', '/api/v1/ventas/31/abonos', ventaJson(saldo: 0));
      await e.montar(tester, const PagosPage());
      await pulsar(tester, 'Carlos López');
      await pulsar(tester, 'Registrar abono');
      await tester.tap(find.text('Liquidar saldo completo'));
      await tester.pump();
      e.ok('GET', '/api/v1/pagos/pendientes', []);
      await pulsar(tester, 'Guardar');
      expect(
        find.text('No hay pagos pendientes con estos filtros'),
        findsOneWidget,
      );
    },
  );
}
