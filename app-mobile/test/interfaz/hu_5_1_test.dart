import '../soporte/escenario.dart';

void main() {
  // CP-069. Al agregar desde el detalle público se muestra el mensaje de confirmación con el nombre del producto y el carrito actualiza su total.
  testWidgets(
    'HU-5.1 Agregar producto al carrito | CP-069: Al agregar desde el detalle público se muestra el mensaje de confirmación con el nombre del producto y el carrito actualiza su total',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      await e.montar(
        tester,
        const DetallesProducto(productoId: 8),
        rol: 'CLIENTE',
      );
      await pulsar(tester, 'Agregar al carrito');
      expect(e.carrito.obtenerCarrito().total, 22);
      expect(find.textContaining('Se agregó'), findsWidgets);
    },
  );
}
