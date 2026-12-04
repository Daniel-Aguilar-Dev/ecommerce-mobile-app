import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-039. El servicio registra una categoría y rechaza el nombre duplicado.
  testWidgets(
    'HU-2.8 Registrar categoria de productos | CP-039: El servicio registra una categoría y rechaza el nombre duplicado',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final c = await e.categoria();
        expect(c['id'], isNotNull);
        await rechaza(
          () async => (await e.admin).data(
            'POST',
            '/categorias',
            body: {'nombre': c['nombre'], 'descripcion': 'Duplicada'},
          ),
        );
      });
    },
  );
}
