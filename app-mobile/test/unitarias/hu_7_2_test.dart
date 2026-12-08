import '../soporte/escenario.dart';

void main() {
  // CP-116. El ViewModel carga el historial y conserva el origen mediante pedidoId: null para venta directa y un identificador para venta por pedido.
  test('HU-7.2 Consultar historial de ventas | CP-116: El ViewModel carga el historial y conserva el origen mediante pedidoId: null para venta directa y un identificador para venta por pedido', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    e.ok('GET', '/api/v1/ventas', [
      ventaJson(credito: false, saldo: 0),
      ventaJson(id: 32, pedidoId: 21, saldo: 0),
    ]);
    await e.ventaVM.cargar();
    expect(e.ventaVM.ventas, hasLength(2));
    expect(e.ventaVM.ventas.first.pedidoId, isNull);
    expect(e.ventaVM.ventas.last.pedidoId, 21);
  });
}
