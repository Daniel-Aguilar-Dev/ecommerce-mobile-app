import 'package:flutter/foundation.dart';
import 'package:ecommerce_app/features/pagos/domain/pago_pendiente.dart';
import 'package:ecommerce_app/features/pagos/domain/pago_repository.dart';
import 'package:ecommerce_app/ventas/domain/metodo_pago.dart';

class PagosViewModel extends ChangeNotifier {
  PagosViewModel({required PagoRepository repository}) : _repository = repository;
  final PagoRepository _repository;
  List<PagoPendiente> _pagos = [];
  bool _loading = false;
  String? _error;
  DateTime? desde;
  DateTime? hasta;
  String filtroCliente = '';
  List<PagoPendiente> get pagos => List.unmodifiable(_pagos);
  bool get loading => _loading;
  String? get error => _error;
  List<PagoPendiente> get filtrados => _pagos.where((p) => p.cliente.toLowerCase().contains(filtroCliente.toLowerCase())).toList();

  Future<void> cargar({required bool cliente}) async {
    _loading = true; _error = null; notifyListeners();
    try { _pagos = await _repository.listar(cliente: cliente, desde: desde, hasta: hasta); }
    catch (e) { _error = e.toString().replaceFirst('Exception: ', ''); }
    finally { _loading = false; notifyListeners(); }
  }

  void setFiltroCliente(String value) { filtroCliente = value; notifyListeners(); }
  Future<bool> abonar({required int ventaId, required double monto, required MetodoPago metodo, required bool liquidar, required bool cliente}) async {
    _loading = true; _error = null; notifyListeners();
    try { await _repository.abonar(ventaId: ventaId, monto: monto, metodo: metodo, liquidar: liquidar); await cargar(cliente: cliente); return true; }
    catch (e) { _error = e.toString().replaceFirst('Exception: ', ''); return false; }
    finally { _loading = false; notifyListeners(); }
  }
}
