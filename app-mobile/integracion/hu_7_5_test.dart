import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-127. Un abono de diez pesos reduce el saldo de 44 a 34 y se agrega al historial de la misma venta.
  testWidgets(
    'HU-7.5 Registrar pago de venta pendiente | CP-127: Un abono de diez pesos reduce el saldo de 44 a 34 y se agrega al historial de la misma venta',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final v = await e.venta(await e.producto(), credito: true);
        await e.abonar(v);
        final r = await (await e.empleado).data('GET', '/ventas/${v['id']}');
        expect(r['id'], v['id']);
        expect(r['saldoPendiente'], 34);
        expect((r['pagos'] as List).any((x) => x['monto'] == 10), isTrue);
      });
    },
  );
}
