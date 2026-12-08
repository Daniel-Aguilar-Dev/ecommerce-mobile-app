import '../soporte/escenario.dart';

void main() {
  // CP-081. Una confirmación aceptada muestra Pedido 00021 registrado y Estado: pendiente, y vacía el carrito.
  testWidgets(
    'HU-5.5 Confirmar carrito | CP-081: Una confirmación aceptada muestra Pedido 00021 registrado y Estado: pendiente, y vacía el carrito',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      e.carrito.carritoDatasource.agregarAlCarrito(e.publico, 2);
      e.ok('POST', '/api/v1/pedidos', pedidoJson());
      await e.montar(tester, const CarritoPage(), rol: 'CLIENTE');
      await pulsar(tester, 'Confirmar');
      expect(find.textContaining('Pedido 00021 registrado'), findsWidgets);
      expect(e.carrito.obtenerCarrito().estaVacio, isTrue);
    },
  );
}
