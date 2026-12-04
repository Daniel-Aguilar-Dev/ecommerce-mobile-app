import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-136. Mis pagos pendientes incluye la deuda propia y excluye la deuda creada para otro cliente.
  testWidgets(
    'HU-8.3 Consultar mis compras con pago pendiente | CP-136: Mis pagos pendientes incluye la deuda propia y excluye la deuda creada para otro cliente',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final p = await e.producto();
        final propia = await e.venta(p, credito: true);
        final u = await e.registrarCliente();
        final otro = await e.login(u['correo'], 'Cliente123*');
        final ajena = await e.venta(
          p,
          credito: true,
          clienteId: otro.usuario['id'],
        );
        final lista = await (await e.cliente).data(
          'GET',
          '/pagos/mis-pendientes',
        ) as List;
        expect(lista.any((x) => x['ventaId'] == propia['id']), isTrue);
        expect(lista.any((x) => x['ventaId'] == ajena['id']), isFalse);
      });
    },
  );
}
