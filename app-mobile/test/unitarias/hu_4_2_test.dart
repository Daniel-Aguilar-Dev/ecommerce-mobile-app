import '../soporte/escenario.dart';

void main() {
  // CP-062. El ViewModel conserva una venta aceptada y comunica stock insuficiente sin devolver una venta.
  test('HU-4.2 Generar salida automática por venta presencial | CP-062: El ViewModel conserva una venta aceptada y comunica stock insuficiente sin devolver una venta', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    e.ok('POST', '/api/v1/ventas', ventaJson(saldo: 0, credito: false));
    final venta = await e.ventaVM.crear(
      items: [
        {'productoId': 8, 'cantidad': 2},
      ],
      metodoPago: MetodoPago.M_EFECTIVO,
      credito: false,
    );
    expect(venta!.detalles.single.cantidad, 2);
    e.error('POST', '/api/v1/ventas', 'Stock insuficiente');
    expect(
      await e.ventaVM.crear(
        items: [
          {'productoId': 8, 'cantidad': 11},
        ],
        metodoPago: MetodoPago.M_EFECTIVO,
        credito: false,
      ),
      isNull,
    );
    expect(e.ventaVM.errorMessage, contains('Stock insuficiente'));
  });
}
