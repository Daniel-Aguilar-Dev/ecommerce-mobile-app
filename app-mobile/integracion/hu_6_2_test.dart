import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-088. Mis pedidos devuelve el pedido del cliente y excluye un pedido perteneciente a otra cuenta.
  testWidgets(
    'HU-6.2 Consultar mis pedidos | CP-088: Mis pedidos devuelve el pedido del cliente y excluye un pedido perteneciente a otra cuenta',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final p = await e.producto();
        final propio = await e.pedido(p);
        final u = await e.registrarCliente();
        final otro = await e.login(u['correo'], 'Cliente123*');
        final ajeno = await e.pedido(p, comprador: otro);
        final lista =
            await (await e.cliente).data('GET', '/pedidos/cliente') as List;
        expect(lista.any((x) => x['id'] == propio['id']), isTrue);
        expect(lista.any((x) => x['id'] == ajeno['id']), isFalse);
      });
    },
  );
}
