import '../soporte/escenario.dart';

void main() {
  // CP-110. La entrega envía el QR y método de pago. La respuesta aceptada conserva Entregado y ventaId; un rechazo no devuelve pedido.
  test('HU-6.10 Confirmar entrega mediante código QR | CP-110: La entrega envía el QR y método de pago', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    e.ok(
      'PATCH',
      '/api/v1/pedidos/entregar/qr/qr-21',
      pedidoJson(estado: 'PED_ENTREGADO', qr: 'qr-21'),
    );
    final entregado = await e.pedidoVM.entregarPorQr('qr-21', 'M_EFECTIVO');
    expect(e.cuerpoUltimo()['metodo'], 'M_EFECTIVO');
    expect(entregado!.estado, PedidoEstado.PED_ENTREGADO);
    expect(entregado.ventaId, 31);
    e.error('PATCH', '/api/v1/pedidos/entregar/qr/qr-21', 'Ya fue entregado');
    expect(await e.pedidoVM.entregarPorQr('qr-21', 'M_EFECTIVO'), isNull);
  });
}
