import '../soporte/escenario.dart';

void main() {
  // CP-092. La bandeja personal envía el filtro de estado. Una respuesta sin permiso comunica error y apaga la carga.
  test('HU-6.4 Consultar pedidos entrantes | CP-092: La bandeja personal envía el filtro de estado', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    await e.pedidoVM.cargarPedidosPersonal(estado: PedidoEstado.PED_CONFIRMADO);
    expect(e.solicitudes.last.url.queryParameters['estado'], 'PED_CONFIRMADO');
    e.error('GET', '/api/v1/pedidos/personal', 'Acceso denegado', status: 403);
    await e.pedidoVM.cargarPedidosPersonal();
    expect(e.pedidoVM.errorMessage, contains('denegado'));
    expect(e.pedidoVM.isFetching, isFalse);
  });
}
