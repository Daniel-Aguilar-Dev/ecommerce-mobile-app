import 'package:flutter/foundation.dart';
import '../../domain/salida_repository.dart';

class SalidaViewModel extends ChangeNotifier {
  SalidaViewModel({required SalidaRepository repository}) : _repository = repository;
  final SalidaRepository _repository;
  bool _guardando = false;
  String? _error;
  bool get guardando => _guardando;
  String? get error => _error;

  Future<bool> registrar({required int productoId, required int cantidad, required String motivo, String? observaciones}) async {
    if (_guardando) return false;
    _guardando = true; _error = null; notifyListeners();
    try {
      await _repository.registrar(productoId: productoId, cantidad: cantidad, motivo: motivo, observaciones: observaciones);
      return true;
    } catch (error) {
      _error = error.toString(); return false;
    } finally {
      _guardando = false; notifyListeners();
    }
  }
}
