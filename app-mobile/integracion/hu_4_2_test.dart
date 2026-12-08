import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-064. Una venta presencial de dos unidades descuenta stock y genera una salida vinculada a esa venta.
  testWidgets(
    'HU-4.2 Generar salida automática por venta presencial | CP-064: Una venta presencial de dos unidades descuenta stock y genera una salida vinculada a esa venta',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final p = await e.producto();
        final v = await e.venta(p);
        expect((await e.productoPorId(p['id']))['stockActual'], 8);
        final filas = (await e.salidas(p))
            .where((x) => x['ventaId'] == v['id'])
            .toList();
        expect(filas, hasLength(1));
        expect(filas.single['cantidad'], 2);
      });
    },
  );
}
