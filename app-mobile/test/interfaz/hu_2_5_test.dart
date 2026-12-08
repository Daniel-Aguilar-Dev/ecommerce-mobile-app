import '../soporte/escenario.dart';

void main() {
  // CP-029. La edición precarga el nombre y la descripción del producto; el stock actual se conserva como dato de consulta, sin campo editable Stock actual.
  testWidgets(
    'HU-2.5 Modificar producto | CP-029: La edición precarga el nombre y la descripción del producto',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      await e.montar(tester, const EditarProductoView(productoId: 8));
      expect(
        tester
            .widget<TextFormField>(campoEtiqueta('Nombre del producto'))
            .controller!
            .text,
        'Coca-Cola 600 ml',
      );
      expect(
        tester
            .widget<TextFormField>(campoEtiqueta('Descripción'))
            .controller!
            .text,
        'Refresco de 600 ml',
      );
      expect(campoEtiqueta('Stock actual'), findsNothing);
    },
  );
}
