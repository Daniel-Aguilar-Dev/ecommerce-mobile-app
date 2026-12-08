import '../soporte/escenario.dart';

void main() {
  // CP-001. AuthViewModel acepta la sesión ADMINISTRADOR devuelta por autenticación y conserva el usuario.
  test('HU-1.1 Iniciar sesión | CP-001: AuthViewModel acepta la sesión ADMINISTRADOR devuelta por autenticación y conserva el usuario', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    await e.sesion();
    expect(e.auth.status, AuthStatus.authenticated);
    expect(e.auth.session!.usuario.rol, 'ADMINISTRADOR');
    expect(e.tokens.access, 'token-de-prueba');
  });

  // CP-013. Ante una cuenta inactiva rechazada por la API, no se establece sesión. Las listas de navegación separan ADMINISTRADOR, EMPLEADO y CLIENTE.
  test('HU-1.1 Iniciar sesión | CP-013: Ante una cuenta inactiva rechazada por la API, no se establece sesión', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    e.error('POST', '/api/v1/auth/login', 'Cuenta desactivada', status: 403);
    expect(
      await e.auth.iniciarSesion(
        correo: 'inactivo@pruebas.test',
        contrasena: 'Admin123*',
      ),
      isFalse,
    );
    expect(e.auth.session, isNull);
    expect(listAdmin.map((i) => i.label), contains('Usuarios'));
    expect(listEmpleado.map((i) => i.label), isNot(contains('Usuarios')));
    expect(listCliente.map((i) => i.label), isNot(contains('Dashboard')));
  });
}
