import '../soporte/escenario.dart';

void main() {
  // CP-005. La navegación del ADMINISTRADOR muestra Usuarios en el menú; la de EMPLEADO no muestra esa opción.
  testWidgets(
    'HU-1.2 Gestionar usuarios internos (ADMIN/EMPLEADO) | CP-005: La navegación del ADMINISTRADOR muestra Usuarios en el menú',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      await e.montar(tester, const AppShell());
      await abrirMenu(tester);
      expect(find.text('Usuarios'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await asentar(tester);
      await e.montar(tester, const AppShell(), rol: 'EMPLEADO');
      expect(find.text('Usuarios'), findsNothing);
    },
  );
}
