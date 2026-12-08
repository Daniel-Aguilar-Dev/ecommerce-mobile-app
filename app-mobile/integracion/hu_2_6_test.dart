import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-033. Descontinuar conserva el registro privado y lo retira del catálogo público activo.
  testWidgets(
    'HU-2.6 Cambiar estado de un producto | CP-033: Descontinuar conserva el registro privado y lo retira del catálogo público activo',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final p = await e.producto();
        await (await e.admin).data('PATCH', '/productos/${p['id']}');
        expect(
          (await e.productoPorId(p['id']))['estado'],
          'PROD_DESCONTINUADO',
        );
        final r = await e.api.getJson(
          '/api/v1/productos/public?query=${Uri.encodeQueryComponent(p['nombre'] as String)}',
        );
        expect((r['data'] as List).any((x) => x['id'] == p['id']), isFalse);
      });
    },
  );
}
