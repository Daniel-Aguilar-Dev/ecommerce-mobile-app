import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-079. Remover el único producto persiste un carrito vacío con total y contador en cero.
  testWidgets(
    'HU-5.4 Remover producto del carrito | CP-079: Remover el único producto persiste un carrito vacío con total y contador en cero',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final p = await e.producto();
        final c = await e.carrito(p);
        final box = await e.caja();
        final ds = CarritoLocalDatasource(db: box);
        ds.actualizarCarrito(c);
        ds.quitarDelCarrito(p['id']);
        await box.flush();
        expect(ds.obtenerCarrito().estaVacio, isTrue);
        expect(ds.obtenerCarrito().cantidad, 0);
        expect(ds.obtenerCarrito().total, 0);
      });
    },
  );
}
