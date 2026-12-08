import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-045. La modificación conserva el id de categoría y persiste su descripción actualizada.
  testWidgets(
    'HU-2.10 Modificar categoria de productos | CP-045: La modificación conserva el id de categoría y persiste su descripción actualizada',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final c = await e.categoria();
        await (await e.admin).data(
          'PATCH',
          '/categorias/${c['id']}',
          body: {
            'nombre': c['nombre'],
            'descripcion': 'Descripción actualizada',
          },
        );
        final lista = await (await e.admin).data('GET', '/categorias') as List;
        expect(
          lista.firstWhere((x) => x['id'] == c['id'])['descripcion'],
          'Descripción actualizada',
        );
      });
    },
  );
}
