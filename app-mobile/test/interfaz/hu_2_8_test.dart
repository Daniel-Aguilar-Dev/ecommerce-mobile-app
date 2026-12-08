import '../soporte/escenario.dart';

void main() {
  // CP-038. El alta de categoría muestra nombre y descripción; vacíos presentan mensajes. Los límites visuales son 25 para nombre y 50 para descripción.
  testWidgets(
    'HU-2.8 Registrar categoria de productos | CP-038: El alta de categoría muestra nombre y descripción',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      await montarDialogo(e, tester, AddCategoriaDialog(vm: e.categoriaVM));
      expect(find.text('Nombre'), findsWidgets);
      expect(find.text('Descripción'), findsWidgets);
      await pulsar(tester, 'Guardar');
      expect(find.text('El nombre es obligatorio'), findsOneWidget);
      expect(find.text('La descripción es obligatoria'), findsOneWidget);
      final textos = tester
          .widgetList<TextField>(find.byType(TextField))
          .toList();
      expect(textos.map((t) => t.maxLength), containsAll([25, 50]));
    },
  );
}
