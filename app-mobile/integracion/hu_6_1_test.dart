import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-085. Crear el pedido asocia el cliente autenticado, conserva dos unidades en su carrito y no modifica el stock físico.
  testWidgets(
    'HU-6.1 Generar pedido | CP-085: Crear el pedido asocia el cliente autenticado, conserva dos unidades en su carrito y no modifica el stock físico',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final p = await e.producto();
        final pedido = await e.pedido(p);
        expect(pedido['clienteId'], (await e.cliente).usuario['id']);
        expect(pedido['estado'], 'PED_PENDIENTE');
        expect(pedido['carrito']['items'][0]['cantidad'], 2);
        expect((await e.productoPorId(p['id']))['stockActual'], 10);
      });
    },
  );
}
