import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-103. El pedido confirmado puede marcarse listo; el cliente obtiene estado listo y código QR.
  testWidgets(
    'HU-6.7 Marcar pedido como listo para recoger | CP-103: El pedido confirmado puede marcarse listo',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final r = await e.pedidoListo(await e.producto());
        expect(r['estado'], 'PED_LISTO');
        expect(r['codigoQr'], isNotEmpty);
      });
    },
  );
}
