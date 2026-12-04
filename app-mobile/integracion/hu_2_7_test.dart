import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-036. La eliminación lógica retira el producto del catálogo público.
  testWidgets(
    'HU-2.7 Eliminar producto | CP-036: La eliminación lógica retira el producto del catálogo público',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final p = await e.producto();
        await (await e.admin).data('DELETE', '/productos/${p['id']}');
        final r = await e.api.getJson(
          '/api/v1/productos/public?query=${Uri.encodeQueryComponent(p['nombre'] as String)}',
        );
        expect((r['data'] as List).any((x) => x['id'] == p['id']), isFalse);
      });
    },
  );
}
