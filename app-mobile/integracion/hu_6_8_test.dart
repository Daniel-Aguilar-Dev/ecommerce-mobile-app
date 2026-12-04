import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-106. El QR no se expone mientras el pedido está pendiente y sí cuando está listo para el propietario.
  testWidgets(
    'HU-6.8 Generar código QR para pedido listo para recoger | CP-106: El QR no se expone mientras el pedido está pendiente y sí cuando está listo para el propietario',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final p = await e.producto();
        final pedido = await e.pedido(p);
        expect(pedido['codigoQr'], isNull);
        final a = await e.empleado;
        await a.data('PATCH', '/pedidos/confirmar/${pedido['id']}');
        await a.data('PATCH', '/pedidos/listo/${pedido['id']}');
        final r = await (await e.cliente).data(
          'GET',
          '/pedidos/one/cliente/${pedido['id']}',
        );
        expect(r['codigoQr'], isNotEmpty);
      });
    },
  );
}
