import 'package:flutter/foundation.dart';
import 'package:ecommerce_app/features/productos/data/models/producto_params.dart';
import 'package:ecommerce_app/features/productos/domain/producto.dart';
import 'package:ecommerce_app/features/productos/domain/producto_repository.dart';
import 'package:ecommerce_app/features/ventas/domain/venta.dart';
import 'package:ecommerce_app/features/ventas/domain/venta_repository.dart';
import 'package:ecommerce_app/ventas/domain/metodo_pago.dart';

class VentaViewModel extends ChangeNotifier {
  VentaViewModel({
    required VentaRepository ventaRepository,
    required ProductoRepository productoRepository,
  }) : _ventaRepository = ventaRepository,
       _productoRepository = productoRepository;

  final VentaRepository _ventaRepository;
  final ProductoRepository _productoRepository;
  List<Venta> _ventas = [];
  List<Producto> _productos = [];
  List<ClienteVenta> _clientes = [];
  bool _isFetching = false;
  bool _isLoading = false;
  String? _errorMessage;

  List<Venta> get ventas => List.unmodifiable(_ventas);
  List<Producto> get productos => List.unmodifiable(_productos);
  List<ClienteVenta> get clientes => List.unmodifiable(_clientes);
  bool get isFetching => _isFetching;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> cargar() async {
    _isFetching = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _ventaRepository.historial(),
        _productoRepository.listaPersonal(
          const ProductoParams(soloVigentes: true),
        ),
      ]);
      _ventas = results[0] as List<Venta>;
      _productos = results[1] as List<Producto>;
      _clientes = await _ventaRepository.buscarClientes('');
    } catch (error) {
      _errorMessage = _mensaje(error);
    } finally {
      _isFetching = false;
      notifyListeners();
    }
  }

  Future<Venta?> crear({
    required List<Map<String, int>> items,
    required MetodoPago metodoPago,
    required bool credito,
    int? clienteId,
    DateTime? fechaPagoEsperada,
    double? montoInicial,
  }) async => _operar(() => _ventaRepository.crear(
        items: items,
        metodoPago: metodoPago,
        credito: credito,
        clienteId: clienteId,
        fechaPagoEsperada: fechaPagoEsperada,
        montoInicial: montoInicial,
      ));

  Future<Venta?> registrarAbono({
    required int ventaId,
    required double monto,
    required MetodoPago metodoPago,
    required bool liquidar,
  }) async => _operar(() => _ventaRepository.registrarAbono(
        ventaId: ventaId,
        monto: monto,
        metodoPago: metodoPago,
        liquidar: liquidar,
      ));

  Future<Venta?> anular({required int ventaId, required String motivo}) async =>
      _operar(() => _ventaRepository.anular(ventaId: ventaId, motivo: motivo));

  Future<Venta?> _operar(Future<Venta> Function() action) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      return await action();
    } catch (error) {
      _errorMessage = _mensaje(error);
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  String _mensaje(Object error) => error.toString().replaceFirst('Exception: ', '');
}
