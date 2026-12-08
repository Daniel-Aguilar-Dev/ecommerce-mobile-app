import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-070. Agregar un producto público al carrito Hive persiste cantidad y total sin descontar inventario en el servidor.
  testWidgets(
    'HU-5.1 Agregar producto al carrito | CP-070: Agregar un producto público al carrito Hive persiste cantidad y total sin descontar inventario en el servidor',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final p = await e.producto();
        final c = await e.carrito(p);
        final box = await e.caja();
        final ds = CarritoLocalDatasource(db: box);
        ds.agregarAlCarrito(c.items.single.producto, 2);
        await box.flush();
        expect(ds.obtenerCarrito().cantidad, 2);
        expect(ds.obtenerCarrito().total, 44);
        expect((await e.productoPorId(p['id']))['stockActual'], 10);
      });
    },
  );
}
