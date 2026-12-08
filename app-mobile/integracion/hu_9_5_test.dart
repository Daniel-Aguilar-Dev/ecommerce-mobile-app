import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-151. El administrador obtiene los indicadores calculados por el servidor; las cuentas CLIENTE y EMPLEADO reciben rechazo al consultar el dashboard.
  testWidgets(
    'HU-9.5 Control de acceso y cálculo confiable del dashboard | CP-151: El administrador obtiene los indicadores calculados por el servidor',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        expect((await e.dashboard())['utilidadEstimada'], isA<num>());
        await rechaza(
          () async => (await e.cliente).data('GET', '/reportes/dashboard'),
        );
        await rechaza(
          () async => (await e.empleado).data('GET', '/reportes/dashboard'),
        );
      });
    },
  );
}
