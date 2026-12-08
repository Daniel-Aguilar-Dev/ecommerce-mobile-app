import '../soporte/escenario.dart';

void main() {
  // CP-010. El registro envía nombre, apellidos, teléfono, correo y contraseña. Un rechazo de teléfono faltante produce false sin mensaje de éxito.
  test('HU-1.4 Auto-registro de cuenta CLIENTE | CP-010: El registro envía nombre, apellidos, teléfono, correo y contraseña', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    e.ok('POST', '/api/v1/auth/registro', {
      'id': 5,
      'nombre': 'Carlos López',
      'correo': 'carlos.lopez@gmail.com',
      'rol': 'CLIENTE',
    });
    expect(
      await e.auth.registrar(
        nombre: 'Carlos',
        apellidos: 'López',
        correo: 'carlos.lopez@gmail.com',
        telefono: '7771234567',
        contrasena: 'Carlos123*',
      ),
      isTrue,
    );
    expect(e.cuerpoUltimo()['telefono'], '7771234567');
    e.error('POST', '/api/v1/auth/registro', 'El teléfono es obligatorio');
    expect(
      await e.auth.registrar(
        nombre: 'Carlos',
        apellidos: 'López',
        correo: 'carlos.lopez@gmail.com',
        telefono: '',
        contrasena: 'Carlos123*',
      ),
      isFalse,
    );
    expect(e.auth.successMessage, isNull);
  });

  // CP-015. El registro no envía una selección de rol y comunica el rechazo por correo duplicado.
  test('HU-1.4 Auto-registro de cuenta CLIENTE | CP-015: El registro no envía una selección de rol y comunica el rechazo por correo duplicado', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    e.error('POST', '/api/v1/auth/registro', 'El correo ya está registrado');
    expect(
      await e.auth.registrar(
        nombre: 'Carlos',
        apellidos: 'López',
        correo: 'carlos.lopez@gmail.com',
        telefono: '7771234567',
        contrasena: 'Carlos123*',
      ),
      isFalse,
    );
    expect(e.cuerpoUltimo().containsKey('rol'), isFalse);
    expect(e.auth.errorMessage, contains('correo'));
  });
}
