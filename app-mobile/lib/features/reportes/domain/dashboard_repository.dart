import 'dashboard_reporte.dart';

abstract interface class DashboardRepository {
  Future<DashboardReporte> cargar({required PeriodoReporte periodo, required DateTime referencia});
}
