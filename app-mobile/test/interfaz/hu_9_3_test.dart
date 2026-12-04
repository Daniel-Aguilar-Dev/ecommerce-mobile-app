import '../soporte/escenario.dart';

void main() {
  // CP-144. Las alertas de stock bajo muestran el nombre y Stock 5 · Mínimo 5 devueltos por el dashboard.
  testWidgets(
    'HU-9.3 Alertas de stock bajo | CP-144: Las alertas de stock bajo muestran el nombre y Stock 5 · Mínimo 5 devueltos por el dashboard',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      await e.montar(tester, const DashboardPage());
      expect(find.text('Coca-Cola 600 ml'), findsOneWidget);
      expect(find.text('Stock 5 · Mínimo 5'), findsOneWidget);
    },
  );
}
