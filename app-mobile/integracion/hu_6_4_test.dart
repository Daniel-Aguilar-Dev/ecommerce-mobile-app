import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-094. El empleado consulta pedidos pendientes y el cliente no puede consultar el listado del personal.
  testWidgets(
    'HU-6.4 Consultar pedidos entrantes | CP-094: El empleado consulta pedidos pendientes y el cliente no puede consultar el listado del personal',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final p = await e.producto();
        final pedido = await e.pedido(p);
        final lista = await (await e.empleado).data(
          'GET',
          '/pedidos/personal?estado=PED_PENDIENTE',
        ) as List;
        expect(lista.any((x) => x['id'] == pedido['id']), isTrue);
        await rechaza(
          () async => (await e.cliente).data('GET', '/pedidos/personal'),
        );
      });
    },
  );
}
