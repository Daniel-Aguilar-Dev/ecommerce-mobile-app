import '../soporte/escenario.dart';

void main() {
  // CP-056. La pantalla de historial identifica el producto seleccionado mediante el texto Historial de entradas para 8.
  testWidgets(
    'HU-3.2 Consultar historial de entradas | CP-056: La pantalla de historial identifica el producto seleccionado mediante el texto Historial de entradas para 8',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      await e.montar(tester, const HistorialEntradasProducto(productoId: 8));
      expect(find.text('Historial de entradas para 8'), findsOneWidget);
    },
  );
}
