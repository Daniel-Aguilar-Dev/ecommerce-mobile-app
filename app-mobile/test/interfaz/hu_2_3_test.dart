import '../soporte/escenario.dart';

void main() {
  // CP-023. El cliente visualiza nombre y precio del detalle público; el detalle de gestión muestra el mismo producto con datos internos. Un 404 presenta el estado de error.
  testWidgets(
    'HU-2.3 Consultar detalle de un producto | CP-023: El cliente visualiza nombre y precio del detalle público',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      await e.montar(
        tester,
        const DetallesProducto(productoId: 8),
        rol: 'CLIENTE',
      );
      expect(find.text('Coca-Cola 600 ml'), findsWidgets);
      expect(find.textContaining('22.00'), findsWidgets);
      await tester.pumpWidget(const SizedBox.shrink());
      await asentar(tester);
      await e.montar(tester, const DetallesProductoGestion(productoId: 8));
      expect(find.text('Coca-Cola 600 ml'), findsWidgets);
      await tester.pumpWidget(const SizedBox.shrink());
      await asentar(tester);
      e.error(
        'GET',
        '/api/v1/productos/id/99',
        'Producto no encontrado',
        status: 404,
      );
      await e.montar(tester, const DetallesProductoGestion(productoId: 99));
      expect(find.textContaining('Producto no encontrado'), findsWidgets);
    },
  );
}
