import '../soporte/escenario.dart';

void main() {
  // CP-037. nombreValidator acepta Bebidas y rechaza Bebidas123 y un nombre vacío.
  test('HU-2.8 Registrar categoria de productos | CP-037: nombreValidator acepta Bebidas y rechaza Bebidas123 y un nombre vacío', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    expect(nombreValidator('Bebidas'), isNull);
    expect(nombreValidator('Bebidas123'), isNotNull);
    expect(nombreValidator(''), isNotNull);
  });

  // CP-051. La capa de presentación propaga el rechazo de una categoría duplicada y no informa éxito. Los límites visuales de nombre y descripción se verifican en interfaz.
  test('HU-2.8 Registrar categoria de productos | CP-051: La capa de presentación propaga el rechazo de una categoría duplicada y no informa éxito', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    e.error(
      'POST',
      '/api/v1/categorias',
      'Ya existe una categoría con ese nombre',
    );
    expect(
      await e.categoriaVM.registrar(
        const CategoriaRequestDto(nombre: 'Bebidas', descripcion: 'Refrescos'),
      ),
      isNull,
    );
    expect(e.categoriaVM.errorMessage, contains('Ya existe'));
    expect(e.categoriaVM.successMessage, isNull);
  });
}
