import '../soporte/escenario.dart';

void main() {
  // CP-011. Registro muestra nombre, apellidos, correo, teléfono, contraseña y confirmación. Sin correo presenta Ingresa tu correo; no ofrece selección de rol.
  testWidgets(
    'HU-1.4 Auto-registro de cuenta CLIENTE | CP-011: Registro muestra nombre, apellidos, correo, teléfono, contraseña y confirmación',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      await e.montar(tester, const RegisterView());
      expect(find.byType(TextFormField), findsNWidgets(6));
      tester.state<FormState>(find.byType(Form)).validate();
      await tester.pump();
      expect(find.text('Ingresa tu correo'), findsOneWidget);
      expect(find.byType(DropdownButtonFormField<String>), findsNothing);
    },
  );
}
