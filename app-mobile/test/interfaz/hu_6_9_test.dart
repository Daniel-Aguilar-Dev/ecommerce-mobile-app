import '../soporte/escenario.dart';

void main() {
  // CP-108. Simulando el resultado de lectura de QR, se muestra el pedido para verificar cliente, productos y estado. Un QR inválido produce un mensaje claro.
  testWidgets(
    'HU-6.9 Escanear código QR del pedido | CP-108: Simulando el resultado de lectura de QR, se muestra el pedido para verificar cliente, productos y estado',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      e.ok(
        'GET',
        '/api/v1/pedidos/qr/qr-21',
        pedidoJson(estado: 'PED_LISTO', qr: 'qr-21'),
      );
      await e.montar(tester, const PedidosPage(), rol: 'EMPLEADO');
      await resultadoEscaneo(tester, 'qr-21');
      expect(find.text('Cliente: Carlos López'), findsWidgets);
      expect(find.textContaining('Coca-Cola 600 ml'), findsWidgets);
      expect(find.text('Continuar'), findsOneWidget);
      await pulsar(tester, 'Cerrar');
      e.error(
        'GET',
        '/api/v1/pedidos/qr/invalido',
        'El código no corresponde a un pedido válido',
        status: 404,
      );
      await resultadoEscaneo(tester, 'invalido');
      expect(find.textContaining('El código no corresponde'), findsWidgets);
    },
  );
}
