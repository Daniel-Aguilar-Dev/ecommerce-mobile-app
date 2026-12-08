import '../soporte/escenario.dart';

void main() {
  // CP-137. Cambiar entre Día, Semana y Mes envía el periodo correspondiente y conserva las cifras del resumen devueltas por el servidor.
  test('HU-9.1 Resumen financiero por periodo | CP-137: Cambiar entre Día, Semana y Mes envía el periodo correspondiente y conserva las cifras del resumen devueltas por el servidor', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    e.dashboardVM.referencia = DateTime(2026, 1, 10);
    for (final periodo in PeriodoReporte.values) {
      await e.dashboardVM.cambiarPeriodo(periodo);
      expect(e.solicitudes.last.url.queryParameters['periodo'], periodo.api);
      expect(e.dashboardVM.data!.ingresosVentas, 220);
      expect(e.dashboardVM.data!.comprasMercancia, 120);
      expect(e.dashboardVM.data!.perdidasMermas, 20);
    }
  });
}
