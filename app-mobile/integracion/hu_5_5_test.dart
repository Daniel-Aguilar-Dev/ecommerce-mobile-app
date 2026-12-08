import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-082. Confirmar el carrito crea un pedido pendiente del cliente y permite vaciar el carrito local después de la respuesta exitosa.
  testWidgets(
    'HU-5.5 Confirmar carrito | CP-082: Confirmar el carrito crea un pedido pendiente del cliente y permite vaciar el carrito local después de la respuesta exitosa',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final p = await e.producto();
        final c = await e.carrito(p);
        final box = await e.caja();
        final ds = CarritoLocalDatasource(db: box);
        ds.actualizarCarrito(c);
        final pedido = await (await e.cliente).data(
          'POST',
          '/pedidos',
          body: PedidoRequestDto(carrito: ds.obtenerCarrito()).toJson(),
        );
        expect(pedido['estado'], 'PED_PENDIENTE');
        expect(pedido['clienteId'], (await e.cliente).usuario['id']);
        await ds.limpiarCarrito();
        expect(ds.obtenerCarrito().estaVacio, isTrue);
      });
    },
  );
}
