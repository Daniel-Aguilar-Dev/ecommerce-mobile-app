import '../soporte/escenario.dart';

void main() {
  // CP-095. La confirmación aceptada devuelve Confirmado; los rechazos de stock insuficiente o estado incorrecto devuelven null.
  test('HU-6.5 Confirmar pedido | CP-095: La confirmación aceptada devuelve Confirmado', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    e.ok(
      'PATCH',
      '/api/v1/pedidos/confirmar/21',
      pedidoJson(estado: 'PED_CONFIRMADO', cantidad: 3),
    );
    expect(
      (await e.pedidoVM.confirmar(21))!.estado,
      PedidoEstado.PED_CONFIRMADO,
    );
    for (final error in [
      'Stock insuficiente',
      'Solo se confirma un pedido pendiente',
    ]) {
      e.error('PATCH', '/api/v1/pedidos/confirmar/21', error);
      expect(await e.pedidoVM.confirmar(21), isNull);
      expect(e.pedidoVM.errorMessage, error);
    }
  });
}
