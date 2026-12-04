import '../soporte/escenario.dart';

void main() {
  // CP-122. La creación a crédito envía cliente, fecha estimada y monto inicial; la respuesta conserva saldo y cliente asociados.
  test('HU-7.4 Registrar venta a crédito | CP-122: La creación a crédito envía cliente, fecha estimada y monto inicial', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    e.ok('POST', '/api/v1/ventas', ventaJson());
    final venta = await e.ventaVM.crear(
      items: [
        {'productoId': 8, 'cantidad': 2},
      ],
      metodoPago: MetodoPago.M_EFECTIVO,
      credito: true,
      clienteId: 5,
      fechaPagoEsperada: DateTime(2026, 1, 10),
      montoInicial: 0,
    );
    expect(e.cuerpoUltimo()['clienteId'], 5);
    expect(e.cuerpoUltimo()['fechaPagoEsperada'], '2026-01-10');
    expect(venta!.saldoPendiente, 44);
    expect(venta.clienteId, 5);
  });
}
