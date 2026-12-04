import '../soporte/escenario.dart';

void main() {
  // CP-025. La búsqueda por SKU devuelve el producto asociado a 7501055300075. Un 404 produce null y conserva un mensaje de no encontrado.
  test('HU-2.4 Buscar un producto por código de barras | CP-025: La búsqueda por SKU devuelve el producto asociado a 7501055300075', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    expect(
      (await e.productoVM.obtenerUnoPorSKU('7501055300075'))!.sku,
      '7501055300075',
    );
    e.error(
      'GET',
      '/api/v1/productos/sku/0000000000000',
      'Producto no encontrado',
      status: 404,
    );
    expect(await e.productoVM.obtenerUnoPorSKU('0000000000000'), isNull);
    expect(e.productoVM.errorMessage, contains('no encontrado'));
  });
}
