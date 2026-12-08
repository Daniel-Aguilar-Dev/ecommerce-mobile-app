import '../soporte/escenario.dart';

void main() {
  // CP-131. El filtro local por cliente restringe la cartera recibida; las fechas de vencimiento se envían en la consulta del repositorio.
  test('HU-8.2 Consultar ventas con pago pendiente | CP-131: El filtro local por cliente restringe la cartera recibida', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    e.ok('GET', '/api/v1/pagos/pendientes', [
      pagoJson(),
      pagoJson(ventaId: 32, cliente: 'Ana Pérez'),
    ]);
    e.pagosVM.desde = DateTime(2026, 1, 1);
    e.pagosVM.hasta = DateTime(2026, 1, 31);
    await e.pagosVM.cargar(cliente: false);
    e.pagosVM.setFiltroCliente('carlos');
    expect(e.pagosVM.filtrados.single.cliente, 'Carlos López');
    expect(e.solicitudes.last.url.queryParameters['fechaDesde'], '2026-01-01');
    expect(e.solicitudes.last.url.queryParameters['fechaHasta'], '2026-01-31');
  });
}
