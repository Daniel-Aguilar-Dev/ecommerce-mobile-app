import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-142. La utilidad del servidor equivale a ingresos menos costo de mercancía vendida menos pérdidas por merma.
  testWidgets(
    'HU-9.2 Utilidad estimada | CP-142: La utilidad del servidor equivale a ingresos menos costo de mercancía vendida menos pérdidas por merma',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final p = await e.producto();
        await e.venta(p);
        await e.merma(p);
        final r = await e.dashboard();
        expect(
          r['utilidadEstimada'],
          closeTo(
            (r['ingresosVentas'] as num) -
                (r['costoMercanciaVendida'] as num) -
                (r['perdidasMermas'] as num),
            0.01,
          ),
        );
      });
    },
  );
}
