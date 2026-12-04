import '../soporte/escenario.dart';

void main() {
  // CP-028. Una actualización con nombre propio se acepta por el repositorio; el rechazo de un nombre duplicado se devuelve como error y no como éxito.
  test('HU-2.5 Modificar producto | CP-028: Una actualización con nombre propio se acepta por el repositorio', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    e.ok('PUT', '/api/v1/productos/8', productoJson(precio: 24));
    expect(
      (await e.productoVM.actualizar(
        solicitudProducto(precio: 24),
        null,
        8,
      ))!.precioVenta,
      24,
    );
    e.error(
      'PUT',
      '/api/v1/productos/8',
      'Ya existe un producto con ese nombre',
    );
    expect(
      await e.productoVM.actualizar(
        solicitudProducto(nombre: 'Otro producto'),
        null,
        8,
      ),
      isNull,
    );
    expect(e.productoVM.successMessage, isNull);
  });

  // CP-050. La edición conserva los valores de stock enviados y propaga la validación de SKU único del servidor.
  test('HU-2.5 Modificar producto | CP-050: La edición conserva los valores de stock enviados y propaga la validación de SKU único del servidor', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    final dto = solicitudProducto(stock: 20);
    expect(dto.toJson()['stockActual'], 20);
    expect(precioValidator('0', 'Precio obligatorio'), isNotNull);
    e.error('PUT', '/api/v1/productos/8', 'Ya existe un producto con ese SKU');
    expect(await e.productoVM.actualizar(dto, null, 8), isNull);
    expect(e.productoVM.errorMessage, contains('SKU'));
  });
}
