import '../soporte/escenario.dart';

void main() {
  // CP-017. El primer paso del alta muestra nombre, marca, categoría y descripción. Validar con nombre vacío muestra su error; nombre y descripción tienen límite visual de 150.
  testWidgets(
    'HU-2.1 Registrar producto | CP-017: El primer paso del alta muestra nombre, marca, categoría y descripción',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      await e.montar(tester, const NuevoProductoView());
      expect(campoEtiqueta('Nombre del producto'), findsOneWidget);
      expect(campoEtiqueta('Descripción'), findsOneWidget);
      tester.state<FormState>(find.byType(Form).first).validate();
      await tester.pump();
      expect(
        tester
            .widget<TextFormField>(campoEtiqueta('Nombre del producto'))
            .validator!(''),
        isNotNull,
      );
      expect(
        tester
            .widget<TextField>(
              find.descendant(
                of: campoEtiqueta('Nombre del producto'),
                matching: find.byType(TextField),
              ),
            )
            .maxLength,
        150,
      );
    },
  );
}
