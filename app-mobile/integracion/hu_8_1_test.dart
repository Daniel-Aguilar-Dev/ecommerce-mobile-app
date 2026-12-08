import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-130. Liquidar la venta deja su saldo en cero y la retira de los pagos pendientes sin crear otra venta.
  testWidgets(
    'HU-8.1 Actualizar una venta pendiente a Pagada | CP-130: Liquidar la venta deja su saldo en cero y la retira de los pagos pendientes sin crear otra venta',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final v = await e.venta(await e.producto(), credito: true);
        await e.abonar(v, liquidar: true, monto: 44);
        final a = await e.empleado;
        expect(
          (await a.data('GET', '/ventas/${v['id']}'))['saldoPendiente'],
          0,
        );
        final lista = await a.data('GET', '/pagos/pendientes') as List;
        expect(lista.any((x) => x['ventaId'] == v['id']), isFalse);
      });
    },
  );
}
