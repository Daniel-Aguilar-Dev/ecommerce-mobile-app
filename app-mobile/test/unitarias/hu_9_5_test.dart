import '../soporte/escenario.dart';

void main() {
  // CP-149. Solo la navegación ADMINISTRADOR incluye Dashboard. Un rechazo de acceso del servidor deja el dashboard sin datos y expone el error.
  test('HU-9.5 Control de acceso y cálculo confiable del dashboard | CP-149: Solo la navegación ADMINISTRADOR incluye Dashboard', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    expect(listAdmin.map((i) => i.label), contains('Dashboard'));
    expect(listEmpleado.map((i) => i.label), isNot(contains('Dashboard')));
    expect(listCliente.map((i) => i.label), isNot(contains('Dashboard')));
    e.error(
      'GET',
      '/api/v1/reportes/dashboard',
      'Acceso denegado',
      status: 403,
    );
    await e.dashboardVM.cargar();
    expect(e.dashboardVM.data, isNull);
    expect(e.dashboardVM.error, contains('Acceso denegado'));
  });
}
