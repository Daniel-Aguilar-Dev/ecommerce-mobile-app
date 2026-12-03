import 'package:flutter/foundation.dart';
import '../domain/dashboard_reporte.dart';
import '../domain/dashboard_repository.dart';

class DashboardViewModel extends ChangeNotifier {
  DashboardViewModel({required DashboardRepository repository}) : _repository = repository;
  final DashboardRepository _repository;
  PeriodoReporte periodo = PeriodoReporte.mes;
  DateTime referencia = DateTime.now();
  DashboardReporte? data;
  bool cargando = false;
  String? error;

  Future<void> cargar() async {
    cargando = true;
    error = null;
    notifyListeners();
    try {
      data = await _repository.cargar(periodo: periodo, referencia: referencia);
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      cargando = false;
      notifyListeners();
    }
  }

  Future<void> cambiarPeriodo(PeriodoReporte value) async { periodo = value; await cargar(); }
  Future<void> cambiarFecha(DateTime value) async { referencia = value; await cargar(); }
}
