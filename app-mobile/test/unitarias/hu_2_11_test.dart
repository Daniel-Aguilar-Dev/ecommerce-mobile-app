import '../soporte/escenario.dart';

void main() {
  // CP-046. Una eliminación aceptada devuelve true. El rechazo de una categoría con productos asociados devuelve false.
  test('HU-2.11 Eliminar categorias de productos | CP-046: Una eliminación aceptada devuelve true', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    e.ok(
      'DELETE',
      '/api/v1/categorias/3',
      null,
      mensaje: 'Categoría eliminada correctamente',
    );
    expect(await e.categoriaVM.borrar(3), isTrue);
    e.error(
      'DELETE',
      '/api/v1/categorias/3',
      'La categoría tiene productos asociados',
    );
    expect(await e.categoriaVM.borrar(3), isFalse);
    expect(e.categoriaVM.errorMessage, contains('productos asociados'));
  });
}
