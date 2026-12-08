import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-115. La venta presencial persiste dos unidades, total de 44 pesos y pago registrado por 44 pesos.
  testWidgets(
    'HU-7.1 Registrar venta presencial | CP-115: La venta presencial persiste dos unidades, total de 44 pesos y pago registrado por 44 pesos',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final p = await e.producto();
        final v = await e.venta(p);
        final r = await (await e.empleado).data('GET', '/ventas/${v['id']}');
        expect(r['total'], 44);
        expect(r['detalles'][0]['cantidad'], 2);
        expect(r['pagos'][0]['monto'], 44);
        expect(r['responsable'], isNotNull);
      });
    },
  );
}
