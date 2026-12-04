import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-042. El listado de categorías incluye las tres categorías creadas, con id y nombre.
  testWidgets(
    'HU-2.9 Consultar categorias de productos | CP-042: El listado de categorías incluye las tres categorías creadas, con id y nombre',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final cs = [
          await e.categoria(),
          await e.categoria(),
          await e.categoria(),
        ];
        final lista = await (await e.admin).data('GET', '/categorias') as List;
        for (final c in cs) {
          expect(
            lista.any((x) => x['id'] == c['id'] && x['nombre'] == c['nombre']),
            isTrue,
          );
        }
      });
    },
  );
}
