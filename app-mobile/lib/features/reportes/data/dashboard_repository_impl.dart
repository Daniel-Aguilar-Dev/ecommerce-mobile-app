import '../domain/dashboard_reporte.dart';
import '../domain/dashboard_repository.dart';
import 'dashboard_data_source.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  DashboardRepositoryImpl({required DashboardDataSource source}) : _source = source;
  final DashboardDataSource _source;

  @override
  Future<DashboardReporte> cargar({required PeriodoReporte periodo, required DateTime referencia}) =>
      _source.cargar(periodo: periodo, referencia: referencia);
}
