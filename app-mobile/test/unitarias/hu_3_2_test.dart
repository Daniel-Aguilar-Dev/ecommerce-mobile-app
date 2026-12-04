import '../soporte/escenario.dart';

void main() {
  // CP-055. El repositorio de entradas envía el identificador del producto y convierte proveedor, fecha, usuario y cantidades de la respuesta.
  test('HU-3.2 Consultar historial de entradas | CP-055: El repositorio de entradas envía el identificador del producto y convierte proveedor, fecha, usuario y cantidades de la respuesta', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    final rows = await e.entradas.historialProducto(8);
    expect(e.solicitudes.last.url.queryParameters['productoId'], '8');
    expect(rows.single.detalles.single.cantidad, 10);
    expect(rows.single.proveedor, 'Proveedor Centro');
    expect(rows.single.usuarioResponsable, 'admin01');
  });
}
