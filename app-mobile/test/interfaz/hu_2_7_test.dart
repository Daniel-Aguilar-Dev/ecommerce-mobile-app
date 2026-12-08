import '../soporte/escenario.dart';

void main() {
  // CP-035. Antes de eliminar se muestra ¿Eliminar producto?; al confirmar una respuesta aceptada se muestra Producto eliminado correctamente.
  testWidgets(
    'HU-2.7 Eliminar producto | CP-035: Antes de eliminar se muestra ¿Eliminar producto?',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      e.ok(
        'DELETE',
        '/api/v1/productos/8',
        null,
        mensaje: 'Producto eliminado correctamente',
      );
      await montarDialogo(
        e,
        tester,
        DeleteProductoDialog(producto: e.producto, viewModel: e.productoVM),
      );
      expect(find.text('¿Eliminar producto?'), findsOneWidget);
      await pulsar(tester, 'Eliminar');
      expect(find.text('Producto eliminado correctamente'), findsWidgets);
    },
  );
}
