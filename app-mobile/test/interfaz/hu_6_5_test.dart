import '../soporte/escenario.dart';

void main() {
  // CP-096. Un pedido Pendiente del personal ofrece Confirmar y, tras aceptar el servidor, se muestra Confirmado.
  testWidgets(
    'HU-6.5 Confirmar pedido | CP-096: Un pedido Pendiente del personal ofrece Confirmar y, tras aceptar el servidor, se muestra Confirmado',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      e.ok(
        'PATCH',
        '/api/v1/pedidos/confirmar/21',
        pedidoJson(estado: 'PED_CONFIRMADO'),
      );
      await e.montar(tester, const PedidosPage(), rol: 'EMPLEADO');
      e.ok('GET', '/api/v1/pedidos/personal', [
        pedidoJson(estado: 'PED_CONFIRMADO'),
      ]);
      await pulsar(tester, 'Confirmar');
      expect(find.text('confirmado'), findsWidgets);
    },
  );
}
