import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-121. Anular conserva la venta con estado ANULADA, restituye stock y marca su salida como revertida.
  testWidgets(
    'HU-7.3 Anular venta | CP-121: Anular conserva la venta con estado ANULADA, restituye stock y marca su salida como revertida',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final p = await e.producto();
        final v = await e.venta(p);
        final a = await e.admin;
        await a.data(
          'PATCH',
          '/ventas/${v['id']}/anular',
          body: {'motivo': 'Prueba de anulación'},
        );
        expect(
          (await a.data('GET', '/ventas/${v['id']}'))['estado'],
          'ANULADA',
        );
        expect((await e.productoPorId(p['id']))['stockActual'], 10);
        expect(
          (await e.salidas(p))
              .firstWhere((x) => x['ventaId'] == v['id'])['revertida'],
          isTrue,
        );
      });
    },
  );
}
