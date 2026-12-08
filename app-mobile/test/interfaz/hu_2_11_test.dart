import '../soporte/escenario.dart';

void main() {
  // CP-047. Eliminar categoría solicita confirmación y muestra Categoría eliminada correctamente al recibir una respuesta aceptada.
  testWidgets(
    'HU-2.11 Eliminar categorias de productos | CP-047: Eliminar categoría solicita confirmación y muestra Categoría eliminada correctamente al recibir una respuesta aceptada',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      e.ok(
        'DELETE',
        '/api/v1/categorias/3',
        null,
        mensaje: 'Categoría eliminada correctamente',
      );
      await montarDialogo(
        e,
        tester,
        DeleteCategoriaDialog(
          categoria: Categoria(
            id: 3,
            nombre: 'Bebidas',
            descripcion: 'Bebidas frías',
            tieneProductos: false,
          ),
          viewModel: e.categoriaVM,
        ),
      );
      expect(find.text('¿Eliminar categoría?'), findsOneWidget);
      await pulsar(tester, 'Eliminar');
      expect(find.text('Categoría eliminada correctamente'), findsWidgets);
    },
  );
}
