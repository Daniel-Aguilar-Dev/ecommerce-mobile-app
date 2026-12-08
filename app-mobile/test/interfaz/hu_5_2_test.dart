import '../soporte/escenario.dart';

void main() {
  // CP-072. El carrito muestra producto, cantidad, subtotal y total correspondiente a dos unidades de 22.00.
  testWidgets(
    'HU-5.2 Consultar mi carrito de compras | CP-072: El carrito muestra producto, cantidad, subtotal y total correspondiente a dos unidades de 22.00',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      e.carrito.carritoDatasource.agregarAlCarrito(e.publico, 2);
      await e.montar(tester, const CarritoPage(), rol: 'CLIENTE');
      expect(find.text('Coca-Cola 600 ml'), findsOneWidget);
      expect(find.text('2'), findsWidgets);
      expect(find.textContaining('44.00'), findsWidgets);
    },
  );
}
