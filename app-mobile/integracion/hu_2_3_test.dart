import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-024. El detalle público devuelve nombre, precio y stock disponible del producto consultado.
  testWidgets(
    'HU-2.3 Consultar detalle de un producto | CP-024: El detalle público devuelve nombre, precio y stock disponible del producto consultado',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final p = await e.producto(stock: 8);
        final r = await e.api.getJson('/api/v1/productos/public/${p['id']}');
        expect(r['data']['nombre'], p['nombre']);
        expect(r['data']['precio'], 22);
        expect(r['data']['stock'], 8);
      });
    },
  );
}
