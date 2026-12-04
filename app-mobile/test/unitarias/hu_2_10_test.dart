import '../soporte/escenario.dart';

void main() {
  // CP-043. La actualización propaga el rechazo de nombre duplicado sin establecer mensaje de éxito.
  test('HU-2.10 Modificar categoria de productos | CP-043: La actualización propaga el rechazo de nombre duplicado sin establecer mensaje de éxito', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    e.error(
      'PATCH',
      '/api/v1/categorias/3',
      'Ya existe una categoría con ese nombre',
    );
    expect(
      await e.categoriaVM.actualizar(
        const CategoriaRequestDto(
          nombre: 'Refrescos',
          descripcion: 'Bebidas frías',
        ),
        3,
      ),
      isNull,
    );
    expect(e.categoriaVM.errorMessage, contains('Ya existe'));
    expect(e.categoriaVM.successMessage, isNull);
  });
}
