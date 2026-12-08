import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-009. La cuenta cambia su contraseña, puede autenticarse con la nueva y el servidor rechaza la anterior.
  testWidgets(
    'HU-1.3 Cambiar contraseña propia | CP-009: La cuenta cambia su contraseña, puede autenticarse con la nueva y el servidor rechaza la anterior',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final u = await e.interno(rol: 'ADMINISTRADOR');
        final a = await e.login(u['correo'], 'Interno123*');
        await a.data(
          'PUT',
          '/auth/contrasena',
          body: {
            'contrasenaActual': 'Interno123*',
            'contrasenaNueva': 'Nueva123*',
          },
        );
        expect(
          (await e.login(u['correo'], 'Nueva123*')).usuario['id'],
          u['id'],
        );
        await rechaza(() => e.login(u['correo'], 'Interno123*'));
      });
    },
  );
}
