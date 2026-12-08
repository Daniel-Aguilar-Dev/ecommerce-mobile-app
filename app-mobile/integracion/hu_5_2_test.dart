import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-073. El carrito se conserva al cerrar y reabrir la caja Hive del mismo dispositivo; otra caja local inicia vacía.
  testWidgets(
    'HU-5.2 Consultar mi carrito de compras | CP-073: El carrito se conserva al cerrar y reabrir la caja Hive del mismo dispositivo',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final p = await e.producto();
        final c = await e.carrito(p);
        final box = await e.caja();
        final path = File(box.path!).parent.path;
        CarritoLocalDatasource(db: box).actualizarCarrito(c);
        await box.flush();
        await box.close();
        final reabierta = await e.caja(path: path);
        expect(
          CarritoLocalDatasource(db: reabierta).obtenerCarrito().cantidad,
          2,
        );
        final otra = await e.caja(nombre: 'otro_dispositivo');
        expect(
          CarritoLocalDatasource(db: otra).obtenerCarrito().estaVacio,
          isTrue,
        );
      });
    },
  );
}
