import '../soporte/escenario.dart';

void main() {
  // CP-105. Mostrar código QR aparece para un pedido Listo para recoger con código; no aparece para Pendiente ni Confirmado.
  testWidgets(
    'HU-6.8 Generar código QR para pedido listo para recoger | CP-105: Mostrar código QR aparece para un pedido Listo para recoger con código',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      e.ok('GET', '/api/v1/pedidos/cliente', [
        pedidoJson(estado: 'PED_LISTO', qr: 'qr-21'),
      ]);
      await e.montar(tester, const PedidosPage(), rol: 'CLIENTE');
      expect(find.text('Mostrar código QR'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await asentar(tester);
      e.ok('GET', '/api/v1/pedidos/cliente', [
        pedidoJson(),
        pedidoJson(id: 22, estado: 'PED_CONFIRMADO'),
      ]);
      await e.montar(tester, const PedidosPage(), rol: 'CLIENTE');
      expect(find.text('Mostrar código QR'), findsNothing);
    },
  );
}
