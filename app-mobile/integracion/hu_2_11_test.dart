import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-048. Se elimina una categoría vacía; el servidor rechaza eliminar una categoría con productos.
  testWidgets(
    'HU-2.11 Eliminar categorias de productos | CP-048: Se elimina una categoría vacía',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final c = await e.categoria();
        await (await e.admin).data('DELETE', '/categorias/${c['id']}');
        final lista = await (await e.admin).data('GET', '/categorias') as List;
        expect(lista.any((x) => x['id'] == c['id']), isFalse);
        final p = await e.producto();
        await rechaza(
          () async => (await e.admin).data(
            'DELETE',
            '/categorias/${p['categoria']['id']}',
          ),
        );
      });
    },
  );
}
