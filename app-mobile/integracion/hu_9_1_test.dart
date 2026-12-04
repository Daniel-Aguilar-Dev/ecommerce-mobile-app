import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-139. Una venta de dos unidades incrementa ingresos del día en 44 y costo de mercancía vendida en 24 pesos; se consultan día, semana y mes.
  testWidgets(
    'HU-9.1 Resumen financiero por periodo | CP-139: Una venta de dos unidades incrementa ingresos del día en 44 y costo de mercancía vendida en 24 pesos',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final p = await e.producto();
        final antes = await e.dashboard();
        await e.venta(p);
        final despues = await e.dashboard();
        expect(
          (despues['ingresosVentas'] as num) - (antes['ingresosVentas'] as num),
          closeTo(44, 0.01),
        );
        expect(
          (despues['costoMercanciaVendida'] as num) -
              (antes['costoMercanciaVendida'] as num),
          closeTo(24, 0.01),
        );
        for (final periodo in ['DIA', 'SEMANA', 'MES']) {
          expect((await e.dashboard(periodo: periodo))['periodo'], periodo);
        }
      });
    },
  );
}
