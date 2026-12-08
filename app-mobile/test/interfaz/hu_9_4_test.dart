import '../soporte/escenario.dart';

void main() {
  // CP-147. Los adeudos muestran cliente, saldo y fecha estimada; una fecha vencida resalta el saldo en rojo.
  testWidgets(
    'HU-9.4 Clientes con adeudos (pagos pendientes) | CP-147: Los adeudos muestran cliente, saldo y fecha estimada',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      await e.montar(tester, const DashboardPage());
      expect(find.text('Carlos López'), findsOneWidget);
      expect(find.textContaining('Fecha estimada'), findsOneWidget);
      final importes = tester.widgetList<Text>(find.textContaining('34.00'));
      expect(importes.any((t) => t.style?.color == Colors.red), isTrue);
    },
  );
}
