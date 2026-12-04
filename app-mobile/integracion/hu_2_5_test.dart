import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-030. La modificación multipart conserva el id y persiste el nuevo precio de venta.
  testWidgets(
    'HU-2.5 Modificar producto | CP-030: La modificación multipart conserva el id y persiste el nuevo precio de venta',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final p = await e.producto();
        await (await e.admin).multipart(
          'PUT',
          '/productos/${p['id']}',
          e.datosProducto(p, precio: 24),
        );
        final actualizado = await e.productoPorId(p['id']);
        expect(actualizado['id'], p['id']);
        expect(actualizado['precioVenta'], 24);
      });
    },
  );
}
