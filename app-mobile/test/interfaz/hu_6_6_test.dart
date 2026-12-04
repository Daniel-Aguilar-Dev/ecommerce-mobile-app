import '../soporte/escenario.dart';

void main() {
  // CP-099. Rechazar abre el diálogo Motivo. Al enviar Sin existencias y recibir éxito se actualiza el pedido a Cancelado.
  testWidgets(
    'HU-6.6 Rechazar pedido | CP-099: Rechazar abre el diálogo Motivo',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      e.ok(
        'PATCH',
        '/api/v1/pedidos/rechazar/21',
        pedidoJson(estado: 'PED_CANCELADO'),
      );
      await e.montar(tester, const PedidosPage(), rol: 'EMPLEADO');
      await pulsar(tester, 'Rechazar');
      expect(find.text('Motivo'), findsOneWidget);
      await tester.enterText(find.byType(TextField).last, 'Sin existencias');
      e.ok('GET', '/api/v1/pedidos/personal', [
        pedidoJson(estado: 'PED_CANCELADO'),
      ]);
      await pulsar(tester, 'Rechazar');
      expect(find.text('Cancelado'), findsWidgets);
    },
  );
}
