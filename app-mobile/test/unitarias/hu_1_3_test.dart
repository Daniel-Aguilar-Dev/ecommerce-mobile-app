import '../soporte/escenario.dart';

void main() {
  // CP-007. El cliente autenticado envía contraseña actual y nueva al endpoint de cambio; propaga un rechazo de contraseña actual incorrecta.
  test('HU-1.3 Cambiar contraseña propia | CP-007: El cliente autenticado envía contraseña actual y nueva al endpoint de cambio', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    e.ok('PUT', '/api/v1/auth/contrasena', null);
    await e.protegida.requestJson(
      'PUT',
      '/api/v1/auth/contrasena',
      body: {
        'contrasenaActual': 'Admin123*',
        'contrasenaNueva': 'NuevaAdmin123*',
      },
    );
    expect(e.cuerpoUltimo()['contrasenaActual'], 'Admin123*');
    e.error('PUT', '/api/v1/auth/contrasena', 'Contraseña actual incorrecta');
    await expectLater(
      e.protegida.requestJson(
        'PUT',
        '/api/v1/auth/contrasena',
        body: {
          'contrasenaActual': 'Incorrecta123*',
          'contrasenaNueva': 'NuevaAdmin123*',
        },
      ),
      throwsA(isA<ApiException>()),
    );
  });
}
