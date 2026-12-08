import '../soporte/escenario.dart';

void main() {
  // CP-026. La vista posterior al escaneo muestra el producto encontrado y sus acciones de consulta/venta. Un código inexistente muestra Producto no encontrado.
  testWidgets(
    'HU-2.4 Buscar un producto por código de barras | CP-026: La vista posterior al escaneo muestra el producto encontrado y sus acciones de consulta/venta',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      await e.montar(
        tester,
        const EscanearProductoPageTwo(sku: '7501055300075'),
        rol: 'EMPLEADO',
      );
      expect(find.text('Coca-Cola 600 ml'), findsWidgets);
      expect(find.textContaining('Agregar'), findsWidgets);
      await tester.pumpWidget(const SizedBox.shrink());
      await asentar(tester);
      e.error(
        'GET',
        '/api/v1/productos/sku/0000000000000',
        'Producto no encontrado',
        status: 404,
      );
      await e.montar(
        tester,
        const EscanearProductoPageTwo(sku: '0000000000000'),
        rol: 'EMPLEADO',
      );
      expect(find.text('Producto no encontrado'), findsOneWidget);
    },
  );
}
