import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-145. Al bajar el stock al mínimo aparece la alerta; una entrada que lo supera retira el producto de las alertas.
  testWidgets(
    'HU-9.3 Alertas de stock bajo | CP-145: Al bajar el stock al mínimo aparece la alerta',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final p = await e.producto(stock: 2, minimo: 1);
        await e.merma(p);
        expect(
          ((await e.dashboard())['stockBajo'] as List).any(
            (x) => x['productoId'] == p['id'],
          ),
          isTrue,
        );
        await e.entrada(p);
        expect(
          ((await e.dashboard())['stockBajo'] as List).any(
            (x) => x['productoId'] == p['id'],
          ),
          isFalse,
        );
      });
    },
  );
}
