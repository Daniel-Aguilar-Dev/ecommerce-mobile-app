import '../soporte/escenario.dart';

void main() {
  // CP-032. El diálogo de estado identifica la descontinuación del producto y, al confirmar la acción, presenta Producto descontinuado correctamente.
  testWidgets(
    'HU-2.6 Cambiar estado de un producto | CP-032: El diálogo de estado identifica la descontinuación del producto y, al confirmar la acción, presenta Producto descontinuado correctamente',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      e.ok(
        'PATCH',
        '/api/v1/productos/8',
        null,
        mensaje: 'Producto descontinuado correctamente',
      );
      await montarDialogo(
        e,
        tester,
        StatusProductoDialog(producto: e.producto, viewModel: e.productoVM),
      );
      expect(find.text('¿Descontinuar producto?'), findsOneWidget);
      await pulsar(tester, 'Eliminar');
      expect(find.text('Producto descontinuado correctamente'), findsWidgets);
    },
  );
}
