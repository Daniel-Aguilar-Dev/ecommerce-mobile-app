import 'package:flutter/foundation.dart';
import '../../domain/entrada_repository.dart';

class EntradaViewModel extends ChangeNotifier {
  EntradaViewModel({required EntradaRepository repository}) : _repository = repository;

  final EntradaRepository _repository;
  bool _guardando = false;
  String? _error;

  bool get guardando => _guardando;
  String? get error => _error;

  void limpiarMensajes() {
    _error = null;
    notifyListeners();
  }

  Future<bool> registrar({
    required int productoId,
    required int cantidad,
    required double precioCompra,
    required double precioVenta,
    required String proveedor,
    required DateTime fecha,
  }) async {
    if (_guardando) return false;
    _guardando = true;
    _error = null;
    notifyListeners();
    try {
      await _repository.registrar(
        productoId: productoId,
        cantidad: cantidad,
        precioCompra: precioCompra,
        precioVenta: precioVenta,
        proveedor: proveedor.trim(),
        fecha: fecha,
      );
      return true;
    } catch (error) {
      _error = error.toString();
      return false;
    } finally {
      _guardando = false;
      notifyListeners();
    }
  }
}
