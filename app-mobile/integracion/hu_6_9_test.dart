import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-109. El personal consulta un pedido listo por su QR; el cliente no tiene acceso a la consulta del personal por QR.
  testWidgets(
    'HU-6.9 Escanear código QR del pedido | CP-109: El personal consulta un pedido listo por su QR',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final r = await e.pedidoListo(await e.producto());
        final codigo = r['codigoQr'];
        expect(
          (await (await e.empleado).data('GET', '/pedidos/qr/$codigo'))['id'],
          r['id'],
        );
        await rechaza(
          () async => (await e.cliente).data('GET', '/pedidos/qr/$codigo'),
        );
      });
    },
  );
}
