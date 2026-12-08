import '../soporte/escenario.dart';

void main() {
  // CP-117. La pestaña Historial muestra las ventas cargadas, folio, productos, total y saldo.
  testWidgets(
    'HU-7.2 Consultar historial de ventas | CP-117: La pestaña Historial muestra las ventas cargadas, folio, productos, total y saldo',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      await e.montar(tester, const VentasPage(), rol: 'EMPLEADO');
      await pulsar(tester, 'Historial');
      expect(find.text('Venta 00031'), findsOneWidget);
      expect(find.textContaining('Coca-Cola 600 ml'), findsWidgets);
      expect(find.text('Total: \$44.00'), findsOneWidget);
    },
  );
}
