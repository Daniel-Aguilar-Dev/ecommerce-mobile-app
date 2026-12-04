import '../soporte/escenario.dart';

void main() {
  // CP-086. La consulta del cliente usa /cliente y conserva cada estado recibido; un rechazo de pedido ajeno se propaga sin devolver datos.
  test('HU-6.2 Consultar mis pedidos | CP-086: La consulta del cliente usa /cliente y conserva cada estado recibido', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    final estados = [
      'PED_PENDIENTE',
      'PED_CONFIRMADO',
      'PED_LISTO',
      'PED_ENTREGADO',
      'PED_CANCELADO',
    ];
    e.ok('GET', '/api/v1/pedidos/cliente', [
      for (var i = 0; i < estados.length; i++)
        pedidoJson(id: 21 + i, estado: estados[i]),
    ]);
    await e.pedidoVM.cargarMisPedidos();
    expect(e.pedidoVM.pedidos, hasLength(5));
    expect(e.solicitudes.last.url.path, '/api/v1/pedidos/cliente');
    e.error(
      'GET',
      '/api/v1/pedidos/one/cliente/99',
      'Pedido ajeno',
      status: 403,
    );
    await expectLater(e.pedidos.getMiPedido(99), throwsA(isA<ApiException>()));
  });
}
