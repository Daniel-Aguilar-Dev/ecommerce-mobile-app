import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-012. El auto-registro crea una cuenta CLIENTE que puede iniciar sesión; un correo duplicado es rechazado.
  testWidgets(
    'HU-1.4 Auto-registro de cuenta CLIENTE | CP-012: El auto-registro crea una cuenta CLIENTE que puede iniciar sesión',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final u = await e.registrarCliente();
        final a = await e.login(u['correo'], 'Cliente123*');
        expect(a.usuario['rol'], 'CLIENTE');
        await rechaza(
          () => e.api.postJson(
            '/api/v1/auth/registro',
            body: {
              'nombre': 'Carlos',
              'apellidos': 'Pruebas',
              'correo': u['correo'],
              'telefono': '7771234567',
              'contrasena': 'Cliente123*',
            },
          ),
        );
      });
    },
  );
}
