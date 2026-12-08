import '../soporte/escenario.dart';

void main() {
  // CP-040. La consulta personal devuelve las categorías recibidas. Un rechazo de acceso se comunica en el ViewModel.
  test('HU-2.9 Consultar categorias de productos | CP-040: La consulta personal devuelve las categorías recibidas', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    await e.categoriaVM.cargar();
    expect(e.categoriaVM.categorias.single.nombre, 'Bebidas');
    e.error('GET', '/api/v1/categorias', 'Acceso denegado', status: 403);
    await e.categoriaVM.cargar();
    expect(e.categoriaVM.errorMessage, contains('Acceso denegado'));
  });
}
