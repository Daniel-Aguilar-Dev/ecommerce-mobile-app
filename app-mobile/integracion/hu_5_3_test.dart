import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-076. Actualizar la cantidad a tres persiste en Hive y recalcula el total a 66 pesos.
  testWidgets(
    'HU-5.3 Ajustar cantidad de unidades de un producto | CP-076: Actualizar la cantidad a tres persiste en Hive y recalcula el total a 66 pesos',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final p = await e.producto();
        final c = await e.carrito(p, cantidad: 3);
        final box = await e.caja();
        final ds = CarritoLocalDatasource(db: box);
        ds.actualizarCarrito(c);
        await box.flush();
        expect(ds.obtenerCarrito().cantidad, 3);
        expect(ds.obtenerCarrito().total, 66);
      });
    },
  );
}
