import '../soporte/escenario.dart';

void main() {
  // CP-008. El diálogo Cambiar contraseña muestra los campos Contraseña actual y Nueva contraseña, ambos ocultos.
  testWidgets(
    'HU-1.3 Cambiar contraseña propia | CP-008: El diálogo Cambiar contraseña muestra los campos Contraseña actual y Nueva contraseña, ambos ocultos',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      await e.montar(tester, const ProfileScreen());
      await pulsar(tester, 'Cambiar contraseña');
      expect(find.text('Contraseña actual'), findsOneWidget);
      expect(find.text('Nueva contraseña'), findsOneWidget);
      final campos = tester
          .widgetList<TextField>(find.byType(TextField))
          .toList();
      expect(campos, hasLength(2));
      expect(campos.every((c) => c.obscureText), isTrue);
    },
  );
}
