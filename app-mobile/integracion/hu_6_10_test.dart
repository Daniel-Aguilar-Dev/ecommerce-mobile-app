import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-112. Entregar por QR genera una venta y una salida; repetir la entrega es rechazado y no duplica la salida.
  testWidgets(
    'HU-6.10 Confirmar entrega mediante código QR | CP-112: Entregar por QR genera una venta y una salida',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final p = await e.producto();
        final r = await e.pedidoListo(p);
        final a = await e.empleado;
        final path = '/pedidos/entregar/qr/${r['codigoQr']}';
        final fin = await a.data('PATCH', path, body: {'metodo': 'M_EFECTIVO'});
        expect(fin['estado'], 'PED_ENTREGADO');
        expect(fin['ventaId'], isNotNull);
        await rechaza(
          () => a.data('PATCH', path, body: {'metodo': 'M_EFECTIVO'}),
        );
        expect(
          (await e.salidas(p)).where((x) => x['ventaId'] == fin['ventaId']),
          hasLength(1),
        );
        expect((await e.productoPorId(p['id']))['stockActual'], 8);
      });
    },
  );
}
