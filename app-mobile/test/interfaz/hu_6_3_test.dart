import '../soporte/escenario.dart';

void main() {
  // CP-090. El cliente puede cancelar un pedido Pendiente; tras una respuesta aceptada se vuelve a cargar y se muestra Cancelado sin acción de cancelar.
  testWidgets(
    'HU-6.3 Cancelar pedido pendiente | CP-090: El cliente puede cancelar un pedido Pendiente',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      e.ok('PATCH', '/api/v1/pedidos/cancelar/21', null);
      await e.montar(tester, const PedidosPage(), rol: 'CLIENTE');
      expect(find.text('Cancelar'), findsOneWidget);
      e.ok('GET', '/api/v1/pedidos/cliente', [
        pedidoJson(estado: 'PED_CANCELADO'),
      ]);
      await pulsar(tester, 'Cancelar');
      expect(find.text('cancelado'), findsWidgets);
      expect(find.text('Cancelar'), findsNothing);
    },
  );
}
