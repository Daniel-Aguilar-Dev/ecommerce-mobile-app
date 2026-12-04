import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-118. El historial del personal incluye la venta creada y su detalle se recupera por id.
  testWidgets(
    'HU-7.2 Consultar historial de ventas | CP-118: El historial del personal incluye la venta creada y su detalle se recupera por id',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final v = await e.venta(await e.producto());
        final a = await e.empleado;
        final lista = await a.data('GET', '/ventas') as List;
        expect(lista.any((x) => x['id'] == v['id']), isTrue);
        expect((await a.data('GET', '/ventas/${v['id']}'))['total'], 44);
      });
    },
  );
}
