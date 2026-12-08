import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-124. La venta a crédito queda asociada al cliente, fecha esperada y saldo pendiente de 44 pesos.
  testWidgets(
    'HU-7.4 Registrar venta a crédito | CP-124: La venta a crédito queda asociada al cliente, fecha esperada y saldo pendiente de 44 pesos',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final v = await e.venta(await e.producto(), credito: true);
        expect(v['credito'], isTrue);
        expect(v['clienteId'], (await e.cliente).usuario['id']);
        expect(v['fechaPagoEsperada'], isNotNull);
        expect(v['saldoPendiente'], 44);
      });
    },
  );
}
