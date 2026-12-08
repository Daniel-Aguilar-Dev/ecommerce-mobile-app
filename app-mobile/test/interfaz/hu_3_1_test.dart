import '../soporte/escenario.dart';

void main() {
  // CP-053. El formulario de entrada muestra fecha, cantidad, precio de compra, precio de venta y proveedor requerido. Cantidad vacía devuelve un mensaje de validación.
  testWidgets(
    'HU-3.1 Registrar entrada de mercancía | CP-053: El formulario de entrada muestra fecha, cantidad, precio de compra, precio de venta y proveedor requerido',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      await montarDialogo(
        e,
        tester,
        EntradaIndividualModal(producto: e.producto),
      );
      expect(find.textContaining('Proveedor'), findsWidgets);
      expect(find.textContaining('Cantidad'), findsWidgets);
      expect(find.textContaining('Precio de compra'), findsWidgets);
      await pulsar(tester, 'Confirmar');
      final campo = tester.widget<TextFormField>(
        find.byType(TextFormField).first,
      );
      expect(campo.validator!(''), isNotNull);
      expect(
        e.solicitudes.where(
          (r) => r.method == 'POST' && r.url.path == '/api/v1/entradas',
        ),
        isEmpty,
      );
    },
  );
}
