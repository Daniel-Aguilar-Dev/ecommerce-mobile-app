import '../test/soporte/entorno_real.dart';

import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // CP-006. El administrador crea una cuenta EMPLEADO y la recupera por correo con rol y estado activo.
  testWidgets(
    'HU-1.2 Gestionar usuarios internos (ADMIN/EMPLEADO) | CP-006: El administrador crea una cuenta EMPLEADO y la recupera por correo con rol y estado activo',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final u = await e.interno();
        expect(u['rol'], 'EMPLEADO');
        expect(u['activo'], isTrue);
        final lista = await (await e.admin).data(
          'GET',
          '/usuarios?query=${u['correo']}',
        ) as List;
        expect(lista.any((x) => x['id'] == u['id']), isTrue);
      });
    },
  );

  // CP-014. El administrador no puede desactivarse ni cambiar su propio rol; desactivar otra cuenta impide su acceso y conserva su registro.
  testWidgets(
    'HU-1.2 Gestionar usuarios internos (ADMIN/EMPLEADO) | CP-014: El administrador no puede desactivarse ni cambiar su propio rol',
    (tester) async {
      final e = await EntornoReal.crear();
      addTearDown(e.cerrar);
      await tester.runAsync(() async {
        final a = await e.admin;
        final id = a.usuario['id'];
        await rechaza(
          () =>
              a.data('PATCH', '/usuarios/$id/estado', body: {'activo': false}),
        );
        await rechaza(
          () => a.data('PATCH', '/usuarios/$id/rol', body: {'rol': 'EMPLEADO'}),
        );
        final u = await e.interno();
        await a.data(
          'PATCH',
          '/usuarios/${u['id']}/estado',
          body: {'activo': false},
        );
        await rechaza(() => e.login(u['correo'], 'Interno123*'));
        final lista =
            await a.data('GET', '/usuarios?query=${u['correo']}') as List;
        expect(lista.firstWhere((x) => x['id'] == u['id'])['activo'], isFalse);
      });
    },
  );
}
