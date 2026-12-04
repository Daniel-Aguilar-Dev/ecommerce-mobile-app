import '../soporte/escenario.dart';

void main() {
  // CP-066. EMPLEADO ve Escanear QR para entregar. CLIENTE no ve la acción de escaneo.
  testWidgets(
    'HU-4.3 Generar salida automática por entrega de pedido | CP-066: EMPLEADO ve Escanear QR para entregar',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      await e.montar(tester, const PedidosPage(), rol: 'EMPLEADO');
      expect(find.text('Escanear QR para entregar'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await asentar(tester);
      await e.montar(tester, const PedidosPage(), rol: 'CLIENTE');
      expect(find.text('Escanear QR para entregar'), findsNothing);
    },
  );
}
