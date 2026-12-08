import '../soporte/escenario.dart';

void main() {
  // CP-128. Liquidar envía liquidar=true a la venta original, devuelve éxito y vuelve a consultar los pagos pendientes.
  test('HU-8.1 Actualizar una venta pendiente a Pagada | CP-128: Liquidar envía liquidar=true a la venta original, devuelve éxito y vuelve a consultar los pagos pendientes', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    e.ok('POST', '/api/v1/ventas/31/abonos', ventaJson(saldo: 0));
    e.ok('GET', '/api/v1/pagos/pendientes', []);
    expect(
      await e.pagosVM.abonar(
        ventaId: 31,
        monto: 44,
        metodo: MetodoPago.M_EFECTIVO,
        liquidar: true,
        cliente: false,
      ),
      isTrue,
    );
    final request = e.solicitudes.firstWhere((r) => r.method == 'POST');
    expect(request.url.path, '/api/v1/ventas/31/abonos');
    expect((jsonDecode(request.body) as Map)['liquidar'], isTrue);
    expect(e.pagosVM.pagos, isEmpty);
  });
}
