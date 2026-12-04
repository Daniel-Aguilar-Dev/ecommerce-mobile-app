import '../soporte/escenario.dart';

void main() {
  // CP-141. La utilidad se muestra como texto calculado, sin campos editables, cuando es negativa.
  testWidgets(
    'HU-9.2 Utilidad estimada | CP-141: La utilidad se muestra como texto calculado, sin campos editables, cuando es negativa',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      e.ok('GET', '/api/v1/reportes/dashboard', dashboardJson(utilidad: -20));
      await e.montar(tester, const DashboardPage());
      expect(find.text('Utilidad estimada'), findsOneWidget);
      expect(find.textContaining('20.00'), findsWidgets);
      expect(find.byType(TextFormField), findsNothing);
      expect(find.byType(TextField), findsNothing);
    },
  );
}
