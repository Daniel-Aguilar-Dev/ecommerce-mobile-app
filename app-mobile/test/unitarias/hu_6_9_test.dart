import '../soporte/escenario.dart';

void main() {
  // CP-107. La búsqueda por QR devuelve el pedido identificado. Un código inválido o un rechazo de acceso produce null y un mensaje claro.
  test('HU-6.9 Escanear código QR del pedido | CP-107: La búsqueda por QR devuelve el pedido identificado', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    e.ok(
      'GET',
      '/api/v1/pedidos/qr/qr-21',
      pedidoJson(estado: 'PED_LISTO', qr: 'qr-21'),
    );
    expect((await e.pedidoVM.buscarQr('qr-21'))!.codigoQr, 'qr-21');
    e.error(
      'GET',
      '/api/v1/pedidos/qr/invalido',
      'El código no corresponde a un pedido válido',
      status: 404,
    );
    expect(await e.pedidoVM.buscarQr('invalido'), isNull);
    expect(e.pedidoVM.errorMessage, contains('no corresponde'));
  });
}
