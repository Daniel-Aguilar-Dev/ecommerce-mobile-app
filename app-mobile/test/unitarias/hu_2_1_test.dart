import '../soporte/escenario.dart';

void main() {
  // CP-016. Las validaciones reutilizables aceptan Coca Cola 600 ml y precio 22.00; rechazan el guion, precios 0 y negativos y campos numéricos vacíos.
  test('HU-2.1 Registrar producto | CP-016: Las validaciones reutilizables aceptan Coca Cola 600 ml y precio 22.00', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    expect(
      letrasNumerosValidator('Coca Cola 600 ml', 'Nombre obligatorio'),
      isNull,
    );
    expect(
      letrasNumerosValidator('Coca-Cola 600 ml', 'Nombre obligatorio'),
      isNotNull,
    );
    expect(precioValidator('22.00', 'Precio obligatorio'), isNull);
    expect(precioValidator('0', 'Precio obligatorio'), isNotNull);
    expect(precioValidator('-1', 'Precio obligatorio'), isNotNull);
    expect(
      numeroPositivoValidator('', 'Stock obligatorio', 999999, true),
      isNotNull,
    );
  });

  // CP-049. Los límites reutilizables rechazan importes superiores a 999999 y cantidades fuera de rango. El ViewModel expone el rechazo de SKU duplicado o categoría requerida recibido del servidor.
  test('HU-2.1 Registrar producto | CP-049: Los límites reutilizables rechazan importes superiores a 999999 y cantidades fuera de rango', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    expect(precioValidator('1000000', 'Precio requerido'), isNotNull);
    expect(
      numeroPositivoValidator('1000000', 'Stock requerido', 999999, true),
      isNotNull,
    );
    e.error('POST', '/api/v1/productos', 'SKU duplicado o categoría requerida');
    final file = await imagenTemporal();
    addTearDown(() => file.parent.delete(recursive: true));
    expect(
      await e.productoVM.registrar(request: solicitudProducto(), file: file),
      isNull,
    );
    expect(e.productoVM.errorMessage, contains('SKU'));
  });
}
