import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-100. Rechazar con motivo cancela el pedido y conserva el motivo en la consulta del cliente.
  testWidgets(
    'HU-6.6 Rechazar pedido | CP-100: Rechazar con motivo cancela el pedido y conserva el motivo en la consulta del cliente',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final p = await e.producto();
        final pedido = await e.pedido(p);
        await (await e.empleado).data(
          'PATCH',
          '/pedidos/rechazar/${pedido['id']}',
          body: {'motivo': 'Producto no disponible'},
        );
        final r = await (await e.cliente).data(
          'GET',
          '/pedidos/one/cliente/${pedido['id']}',
        );
        expect(r['estado'], 'PED_CANCELADO');
        expect(r['motivoRechazo'], 'Producto no disponible');
      });
    },
  );
}
