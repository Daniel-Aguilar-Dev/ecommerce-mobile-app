import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-054. Registrar diez unidades de entrada incrementa el stock de diez a veinte y conserva proveedor y detalle en el historial.
  testWidgets(
    'HU-3.1 Registrar entrada de mercancía | CP-054: Registrar diez unidades de entrada incrementa el stock de diez a veinte y conserva proveedor y detalle en el historial',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final p = await e.producto();
        await e.entrada(p, cantidad: 10);
        expect((await e.productoPorId(p['id']))['stockActual'], 20);
        final lista = await (await e.admin).data(
          'GET',
          '/entradas?productoId=${p['id']}',
        ) as List;
        expect(
          lista.any(
            (x) =>
                x['proveedor'] == 'Proveedor de pruebas' &&
                (x['detalles'] as List).any(
                  (d) => d['productoId'] == p['id'] && d['cantidad'] == 10,
                ),
          ),
          isTrue,
        );
      });
    },
  );
}
