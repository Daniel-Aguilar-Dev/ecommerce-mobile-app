import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-091. Cancelar un pedido pendiente conserva su historial con estado cancelado y no descuenta stock físico.
  testWidgets(
    'HU-6.3 Cancelar pedido pendiente | CP-091: Cancelar un pedido pendiente conserva su historial con estado cancelado y no descuenta stock físico',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final p = await e.producto();
        final pedido = await e.pedido(p);
        final a = await e.cliente;
        await a.data('PATCH', '/pedidos/cancelar/${pedido['id']}');
        final actualizado = await a.data(
          'GET',
          '/pedidos/one/cliente/${pedido['id']}',
        );
        expect(actualizado['estado'], 'PED_CANCELADO');
        expect((await e.productoPorId(p['id']))['stockActual'], 10);
      });
    },
  );
}
