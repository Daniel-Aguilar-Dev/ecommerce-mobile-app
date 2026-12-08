import '../soporte/escenario.dart';

void main() {
  // CP-150. ADMINISTRADOR ve Estadísticas y reportes con Resumen financiero. EMPLEADO y CLIENTE no tienen Dashboard en la navegación visible.
  testWidgets(
    'HU-9.5 Control de acceso y cálculo confiable del dashboard | CP-150: ADMINISTRADOR ve Estadísticas y reportes con Resumen financiero',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      await e.montar(tester, const AppShell());
      expect(find.text('Resumen financiero'), findsOneWidget);
      for (final rol in ['EMPLEADO', 'CLIENTE']) {
        await tester.pumpWidget(const SizedBox.shrink());
        await asentar(tester);
        await e.montar(tester, const AppShell(), rol: rol);
        expect(find.text('Dashboard'), findsNothing);
        expect(find.text('Resumen financiero'), findsNothing);
      }
    },
  );
}
