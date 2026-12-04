import '../soporte/escenario.dart';

void main() {
  // CP-052. La entrada envía producto 8, cantidad 10, costos, proveedor y fecha. Ante cantidad inválida rechazada por la API, el ViewModel devuelve false y deja de guardar.
  test('HU-3.1 Registrar entrada de mercancía | CP-052: La entrada envía producto 8, cantidad 10, costos, proveedor y fecha', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    final vm = EntradaViewModel(repository: e.entradas);
    addTearDown(vm.dispose);
    e.ok('POST', '/api/v1/entradas', entradaJson());
    expect(
      await vm.registrar(
        productoId: 8,
        cantidad: 10,
        precioCompra: 12,
        precioVenta: 22,
        proveedor: 'Proveedor Centro',
        fecha: DateTime(2026, 1, 1),
      ),
      isTrue,
    );
    expect((e.cuerpoUltimo()['detalles'] as List).single['cantidad'], 10);
    e.error('POST', '/api/v1/entradas', 'Cantidad inválida');
    expect(
      await vm.registrar(
        productoId: 8,
        cantidad: 0,
        precioCompra: 12,
        precioVenta: 22,
        proveedor: 'Proveedor Centro',
        fecha: DateTime(2026, 1, 1),
      ),
      isFalse,
    );
    expect(vm.guardando, isFalse);
  });

  // CP-058. Un rechazo por datos requeridos o falta de autorización devuelve false y expone el mensaje de la API.
  test('HU-3.1 Registrar entrada de mercancía | CP-058: Un rechazo por datos requeridos o falta de autorización devuelve false y expone el mensaje de la API', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    final vm = EntradaViewModel(repository: e.entradas);
    addTearDown(vm.dispose);
    e.error('POST', '/api/v1/entradas', 'Acceso denegado', status: 403);
    expect(
      await vm.registrar(
        productoId: 8,
        cantidad: -5,
        precioCompra: 12,
        precioVenta: 22,
        proveedor: '',
        fecha: DateTime(2026, 1, 1),
      ),
      isFalse,
    );
    expect(vm.error, contains('Acceso denegado'));
    expect(vm.guardando, isFalse);
  });
}
