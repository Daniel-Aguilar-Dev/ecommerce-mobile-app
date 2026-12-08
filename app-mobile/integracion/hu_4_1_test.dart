import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-061. La merma descuenta tres unidades, conserva motivo y responsable, e incrementa las pérdidas del día en 36 pesos.
  testWidgets(
    'HU-4.1 Registrar salida por pérdida o merma | CP-061: La merma descuenta tres unidades, conserva motivo y responsable, e incrementa las pérdidas del día en 36 pesos',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final p = await e.producto();
        final antes = await e.dashboard();
        final s = await e.merma(p, cantidad: 3);
        expect((await e.productoPorId(p['id']))['stockActual'], 7);
        expect(s['motivo'], 'DANADO');
        expect(s['usuarioResponsable'], isNotNull);
        final despues = await e.dashboard();
        expect(
          (despues['perdidasMermas'] as num) - (antes['perdidasMermas'] as num),
          closeTo(36, 0.01),
        );
      });
    },
  );
}
