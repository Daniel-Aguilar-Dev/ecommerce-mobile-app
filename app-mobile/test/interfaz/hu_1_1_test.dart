import '../soporte/escenario.dart';

void main() {
  // CP-002. Con un correo válido y contraseña incorrecta se muestra Usuario o contraseña incorrectos; no se establece sesión.
  testWidgets(
    'HU-1.1 Iniciar sesión | CP-002: Con un correo válido y contraseña incorrecta se muestra Usuario o contraseña incorrectos',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      await e.montar(tester, const LoginView());
      e.auth.expirarSesion();
      e.error(
        'POST',
        '/api/v1/auth/login',
        'Usuario o contraseña incorrectos',
        status: 400,
      );
      await llenar(tester, 0, 'admin01@pruebas.test');
      await llenar(tester, 1, '123456');
      await pulsar(tester, 'Iniciar sesión');
      expect(find.text('Usuario o contraseña incorrectos'), findsOneWidget);
      expect(e.auth.session, isNull);
    },
  );
}
