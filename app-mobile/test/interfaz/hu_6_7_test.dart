import '../soporte/escenario.dart';

void main() {
  // CP-102. Un pedido Confirmado permite Marcar listo; después de la respuesta se muestra Listo para recoger.
  testWidgets(
    'HU-6.7 Marcar pedido como listo para recoger | CP-102: Un pedido Confirmado permite Marcar listo',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      e.ok('GET', '/api/v1/pedidos/personal', [
        pedidoJson(estado: 'PED_CONFIRMADO'),
      ]);
      e.ok(
        'PATCH',
        '/api/v1/pedidos/listo/21',
        pedidoJson(estado: 'PED_LISTO', qr: 'qr-21'),
      );
      await e.montar(tester, const PedidosPage(), rol: 'EMPLEADO');
      e.ok('GET', '/api/v1/pedidos/personal', [
        pedidoJson(estado: 'PED_LISTO', qr: 'qr-21'),
      ]);
      await pulsar(tester, 'Marcar listo');
      expect(find.text('Listo para recoger'), findsWidgets);
    },
  );
}
