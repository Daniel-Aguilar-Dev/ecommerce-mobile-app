import '../soporte/escenario.dart';

void main() {
  // CP-078. Remover el producto desde la tarjeta lo elimina de la vista y presenta Tu carrito está vacío.
  testWidgets(
    'HU-5.4 Remover producto del carrito | CP-078: Remover el producto desde la tarjeta lo elimina de la vista y presenta Tu carrito está vacío',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      e.carrito.carritoDatasource.agregarAlCarrito(e.publico, 1);
      await e.montar(tester, const CarritoPage(), rol: 'CLIENTE');
      await tester.tap(find.byIcon(LucideIcons.trash));
      await asentar(tester);
      expect(find.text('Coca-Cola 600 ml'), findsNothing);
      expect(find.text('Tu carrito está vacío'), findsOneWidget);
    },
  );
}
