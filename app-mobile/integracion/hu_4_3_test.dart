import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-067. Confirmar reserva dos unidades sin descontar stock físico; entregar libera la reserva y genera la salida vinculada a la venta.
  testWidgets(
    'HU-4.3 Generar salida automática por entrega de pedido | CP-067: Confirmar reserva dos unidades sin descontar stock físico',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final p = await e.producto();
        final pedido = await e.pedidoListo(p);
        final reservado = await e.productoPorId(p['id']);
        expect(reservado['stockActual'], 10);
        expect(reservado['stockReservado'], 2);
        final entregado = await (await e.empleado).data(
          'PATCH',
          '/pedidos/entregar/qr/${pedido['codigoQr']}',
          body: {'metodo': 'M_EFECTIVO'},
        );
        final fin = await e.productoPorId(p['id']);
        expect(fin['stockActual'], 8);
        expect(fin['stockReservado'], 0);
        expect(
          (await e.salidas(p)).any((x) => x['ventaId'] == entregado['ventaId']),
          isTrue,
        );
      });
    },
  );
}
