import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-021. El personal consulta el inventario; una solicitud sin token al inventario privado es rechazada.
  testWidgets(
    'HU-2.2 Consultar productos | CP-021: El personal consulta el inventario',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final p = await e.producto();
        final lista = await (await e.empleado).data(
          'GET',
          '/productos?query=${Uri.encodeQueryComponent(p['nombre'] as String)}',
        ) as List;
        expect(lista.any((x) => x['id'] == p['id']), isTrue);
        await rechaza(() => e.api.getJson('/api/v1/productos'));
      });
    },
  );
}
