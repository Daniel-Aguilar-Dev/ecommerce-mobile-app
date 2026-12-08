import '../soporte/escenario.dart';

void main() {
  // CP-138. El dashboard muestra Día, Semana y Mes y las cifras del resumen. Seleccionar Día envía periodo DIA al servidor.
  testWidgets(
    'HU-9.1 Resumen financiero por periodo | CP-138: El dashboard muestra Día, Semana y Mes y las cifras del resumen',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      await e.montar(tester, const DashboardPage());
      for (final p in ['Día', 'Semana', 'Mes']) {
        expect(find.text(p), findsOneWidget);
      }
      expect(find.text('Resumen financiero'), findsOneWidget);
      await pulsar(tester, 'Día');
      expect(e.solicitudes.last.url.queryParameters['periodo'], 'DIA');
    },
  );
}
