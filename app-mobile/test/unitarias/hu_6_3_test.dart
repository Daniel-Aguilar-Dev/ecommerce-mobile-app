import '../soporte/escenario.dart';

void main() {
  // CP-089. Cancelar un pedido aceptado devuelve éxito. Los rechazos de pedido ajeno o de estado no permitido se comunican al ViewModel.
  test('HU-6.3 Cancelar pedido pendiente | CP-089: Cancelar un pedido aceptado devuelve éxito', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    e.ok('PATCH', '/api/v1/pedidos/cancelar/21', null);
    await e.pedidoVM.cancelar(21);
    expect(e.pedidoVM.successMessage, 'Pedido cancelado correctamente');
    e.error(
      'PATCH',
      '/api/v1/pedidos/cancelar/21',
      'Solo puedes cancelar tu pedido pendiente',
    );
    await e.pedidoVM.cancelar(21);
    expect(e.pedidoVM.errorMessage, contains('pendiente'));
    expect(e.pedidoVM.successMessage, isNull);
  });
}
