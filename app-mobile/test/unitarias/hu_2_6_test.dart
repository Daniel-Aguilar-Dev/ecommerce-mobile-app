import '../soporte/escenario.dart';

void main() {
  // CP-031. El ViewModel envía PATCH al producto y conserva el mensaje correspondiente a descontinuación o reactivación.
  test('HU-2.6 Cambiar estado de un producto | CP-031: El ViewModel envía PATCH al producto y conserva el mensaje correspondiente a descontinuación o reactivación', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    e.ok(
      'PATCH',
      '/api/v1/productos/8',
      null,
      mensaje: 'Producto descontinuado correctamente',
    );
    expect(await e.productoVM.cambiarEstado(8), isTrue);
    expect(e.productoVM.successMessage, 'Producto descontinuado correctamente');
    e.ok(
      'PATCH',
      '/api/v1/productos/8',
      null,
      mensaje: 'Producto disponible nuevamente',
    );
    expect(await e.productoVM.cambiarEstado(8), isTrue);
    expect(e.productoVM.successMessage, 'Producto disponible nuevamente');
  });
}
