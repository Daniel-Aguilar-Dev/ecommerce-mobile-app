import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-018. El alta multipart persiste SKU, precio y stock; un segundo producto con el mismo SKU es rechazado.
  testWidgets(
    'HU-2.1 Registrar producto | CP-018: El alta multipart persiste SKU, precio y stock',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final p = await e.producto();
        expect(p['stockActual'], 10);
        expect(p['precioVenta'], 22);
        await rechaza(
          () async => (await e.admin).multipart(
            'POST',
            '/productos',
            e.datosProducto({...p, 'nombre': 'Otro ${e.letras(e.unico)}'}),
            file: await e.imagen(),
          ),
        );
      });
    },
  );
}
