import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-027. La consulta privada por SKU devuelve el mismo producto identificado por su id.
  testWidgets(
    'HU-2.4 Buscar un producto por código de barras | CP-027: La consulta privada por SKU devuelve el mismo producto identificado por su id',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final p = await e.producto();
        final r = await (await e.empleado).data(
          'GET',
          '/productos/sku/${p['sku']}',
        );
        expect(r['id'], p['id']);
        expect(r['sku'], p['sku']);
      });
    },
  );
}
