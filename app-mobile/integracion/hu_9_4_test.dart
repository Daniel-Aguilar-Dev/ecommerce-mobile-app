import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-148. La deuda total sube 44 al crear crédito y baja diez al registrar un abono.
  testWidgets(
    'HU-9.4 Clientes con adeudos (pagos pendientes) | CP-148: La deuda total sube 44 al crear crédito y baja diez al registrar un abono',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final p = await e.producto();
        final antes = await e.dashboard();
        final v = await e.venta(p, credito: true);
        final credito = await e.dashboard();
        expect(
          (credito['totalAdeudos'] as num) - (antes['totalAdeudos'] as num),
          closeTo(44, 0.01),
        );
        await e.abonar(v);
        final abono = await e.dashboard();
        expect(
          (abono['totalAdeudos'] as num) - (antes['totalAdeudos'] as num),
          closeTo(34, 0.01),
        );
      });
    },
  );
}
