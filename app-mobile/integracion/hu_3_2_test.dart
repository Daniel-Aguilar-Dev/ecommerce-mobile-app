import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-057. El historial filtrado por producto contiene sus entradas y excluye los detalles de otro producto.
  testWidgets(
    'HU-3.2 Consultar historial de entradas | CP-057: El historial filtrado por producto contiene sus entradas y excluye los detalles de otro producto',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final p = await e.producto();
        final otro = await e.producto();
        await e.entrada(p);
        await e.entrada(otro);
        final lista = await (await e.admin).data(
          'GET',
          '/entradas?productoId=${p['id']}',
        ) as List;
        expect(lista, isNotEmpty);
        for (final r in lista) {
          expect(
            (r['detalles'] as List).any((x) => x['productoId'] == p['id']),
            isTrue,
          );
        }
      });
    },
  );
}
