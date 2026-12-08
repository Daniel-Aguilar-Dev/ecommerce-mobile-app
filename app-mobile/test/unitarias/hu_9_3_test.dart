import '../soporte/escenario.dart';

void main() {
  // CP-143. La respuesta de stock bajo se convierte a nombre, stock actual y mínimo; una respuesta sin alertas deja la lista vacía.
  test('HU-9.3 Alertas de stock bajo | CP-143: La respuesta de stock bajo se convierte a nombre, stock actual y mínimo', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    await e.dashboardVM.cargar();
    final alerta = e.dashboardVM.data!.stockBajo.single;
    expect(alerta.nombre, 'Coca-Cola 600 ml');
    expect(alerta.actual, 5);
    expect(alerta.minimo, 5);
    e.ok(
      'GET',
      '/api/v1/reportes/dashboard',
      dashboardJson()..['stockBajo'] = [],
    );
    await e.dashboardVM.cargar();
    expect(e.dashboardVM.data!.stockBajo, isEmpty);
  });
}
