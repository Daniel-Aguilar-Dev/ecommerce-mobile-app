import '../soporte/escenario.dart';

void main() {
  // CP-134. La consulta del cliente utiliza mis-pendientes y envía el rango de vencimiento, conservando importes e historial recibidos.
  test('HU-8.3 Consultar mis compras con pago pendiente | CP-134: La consulta del cliente utiliza mis-pendientes y envía el rango de vencimiento, conservando importes e historial recibidos', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    e.pagosVM.desde = DateTime(2026, 1, 1);
    e.pagosVM.hasta = DateTime(2026, 1, 31);
    await e.pagosVM.cargar(cliente: true);
    expect(e.solicitudes.last.url.path, '/api/v1/pagos/mis-pendientes');
    expect(e.pagosVM.pagos.single.saldoPendiente, 34);
    expect(e.pagosVM.pagos.single.historial, hasLength(1));
  });
}
