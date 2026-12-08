import '../soporte/escenario.dart';

void main() {
  // CP-044. La edición de categoría precarga nombre y descripción; borrar el nombre y guardar presenta El nombre es obligatorio.
  testWidgets(
    'HU-2.10 Modificar categoria de productos | CP-044: La edición de categoría precarga nombre y descripción',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      await montarDialogo(
        e,
        tester,
        EditCategoriaDialog(
          categoria: Categoria(
            id: 3,
            nombre: 'Bebidas',
            descripcion: 'Bebidas frías',
            tieneProductos: false,
          ),
          vm: e.categoriaVM,
        ),
      );
      expect(
        tester
            .widget<TextFormField>(find.byType(TextFormField).first)
            .controller!
            .text,
        'Bebidas',
      );
      await llenar(tester, 0, '');
      await pulsar(tester, 'Guardar');
      expect(find.text('El nombre es obligatorio'), findsOneWidget);
    },
  );
}
