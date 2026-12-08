import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-003. El servicio autentica con correo y contraseña válidos y devuelve token y rol CLIENTE.
  testWidgets(
    'HU-1.1 Iniciar sesión | CP-003: El servicio autentica con correo y contraseña válidos y devuelve token y rol CLIENTE',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final a = await e.cliente;
        expect(a.token, isNotEmpty);
        expect(a.usuario['rol'], 'CLIENTE');
      });
    },
  );
}
