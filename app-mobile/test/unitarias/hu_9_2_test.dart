import '../soporte/escenario.dart';

void main() {
  // CP-140. El DTO del dashboard conserva utilidad positiva o negativa sin recalcularla ni ofrecer una operación para editarla.
  test('HU-9.2 Utilidad estimada | CP-140: El DTO del dashboard conserva utilidad positiva o negativa sin recalcularla ni ofrecer una operación para editarla', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    for (final utilidad in [80.0, -20.0]) {
      e.ok(
        'GET',
        '/api/v1/reportes/dashboard',
        dashboardJson(utilidad: utilidad),
      );
      await e.dashboardVM.cargar();
      expect(e.dashboardVM.data!.utilidadEstimada, utilidad);
      expect(e.solicitudes.last.method, 'GET');
    }
  });
}
