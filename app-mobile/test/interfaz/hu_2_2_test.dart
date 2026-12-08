import '../soporte/escenario.dart';

void main() {
  // CP-020. El listado vacío del personal presenta una vista de estado sin tarjetas de productos.
  testWidgets(
    'HU-2.2 Consultar productos | CP-020: El listado vacío del personal presenta una vista de estado sin tarjetas de productos',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      e.ok('GET', '/api/v1/productos', []);
      await e.montar(tester, const ProductosPage());
      expect(find.byType(ProductoCard), findsNothing);
      expect(find.byType(StatusView), findsWidgets);
    },
  );
}
