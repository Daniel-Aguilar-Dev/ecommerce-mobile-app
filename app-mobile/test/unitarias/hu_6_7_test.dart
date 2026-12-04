import '../soporte/escenario.dart';

void main() {
  // CP-101. Marcar listo devuelve PED_LISTO y su QR; un rechazo por estado previo incorrecto no produce éxito.
  test('HU-6.7 Marcar pedido como listo para recoger | CP-101: Marcar listo devuelve PED_LISTO y su QR', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    e.ok(
      'PATCH',
      '/api/v1/pedidos/listo/21',
      pedidoJson(estado: 'PED_LISTO', qr: 'qr-21'),
    );
    expect((await e.pedidoVM.marcarListo(21))!.estado, PedidoEstado.PED_LISTO);
    e.error(
      'PATCH',
      '/api/v1/pedidos/listo/21',
      'Solo un confirmado puede marcarse listo',
    );
    expect(await e.pedidoVM.marcarListo(21), isNull);
  });
}
