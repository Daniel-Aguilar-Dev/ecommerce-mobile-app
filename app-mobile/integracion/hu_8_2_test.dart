import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-133. El listado de pagos pendientes filtrado por cliente incluye la venta a crédito y su saldo.
  testWidgets(
    'HU-8.2 Consultar ventas con pago pendiente | CP-133: El listado de pagos pendientes filtrado por cliente incluye la venta a crédito y su saldo',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final v = await e.venta(await e.producto(), credito: true);
        final id = (await e.cliente).usuario['id'];
        final lista = await (await e.empleado).data(
          'GET',
          '/pagos/pendientes?clienteId=$id',
        ) as List;
        expect(
          lista.any(
            (x) => x['ventaId'] == v['id'] && x['saldoPendiente'] == 44,
          ),
          isTrue,
        );
        expect(lista.every((x) => x['clienteId'] == id), isTrue);
      });
    },
  );
}
