import '../soporte/escenario.dart';

void main() {
  // CP-065. La confirmación devuelve estado Confirmado y conserva el identificador del pedido; la reserva y el stock físico se comprueban contra el backend en integración.
  test('HU-4.3 Generar salida automática por entrega de pedido | CP-065: La confirmación devuelve estado Confirmado y conserva el identificador del pedido', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    e.ok(
      'PATCH',
      '/api/v1/pedidos/confirmar/21',
      pedidoJson(estado: 'PED_CONFIRMADO', cantidad: 3),
    );
    final pedido = await e.pedidoVM.confirmar(21);
    expect(pedido!.id, 21);
    expect(pedido.estado, PedidoEstado.PED_CONFIRMADO);
    expect(pedido.carrito.single.cantidad, 3);
  });
}
