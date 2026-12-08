import '../soporte/escenario.dart';

void main() {
  // CP-104. El DTO conserva el QR de un pedido listo y no inventa códigos para pedidos pendientes o confirmados.
  test('HU-6.8 Generar código QR para pedido listo para recoger | CP-104: El DTO conserva el QR de un pedido listo y no inventa códigos para pedidos pendientes o confirmados', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    expect(
      PedidoResponseDto.fromJson(pedidoJson(estado: 'PED_LISTO', qr: 'qr-21'))
          .pedido
          .codigoQr,
      'qr-21',
    );
    for (final estado in ['PED_PENDIENTE', 'PED_CONFIRMADO']) {
      expect(
        PedidoResponseDto.fromJson(pedidoJson(estado: estado)).pedido.codigoQr,
        isNull,
      );
    }
  });
}
