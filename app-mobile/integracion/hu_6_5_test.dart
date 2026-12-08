import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-097. Confirmar un pedido persiste estado confirmado y reserva dos unidades.
  testWidgets(
    'HU-6.5 Confirmar pedido | CP-097: Confirmar un pedido persiste estado confirmado y reserva dos unidades',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final p = await e.producto();
        final pedido = await e.pedido(p);
        final a = await e.empleado;
        await a.data('PATCH', '/pedidos/confirmar/${pedido['id']}');
        expect(
          (await a.data(
            'GET',
            '/pedidos/one/personal/${pedido['id']}',
          ))['estado'],
          'PED_CONFIRMADO',
        );
        expect((await e.productoPorId(p['id']))['stockReservado'], 2);
      });
    },
  );
}
