import 'package:ecommerce_app/features/ventas/data/venta_data_source.dart';
import 'package:ecommerce_app/features/ventas/domain/venta.dart';
import 'package:ecommerce_app/features/ventas/domain/venta_repository.dart';
import 'package:ecommerce_app/ventas/domain/metodo_pago.dart';

class VentaRepositoryImpl implements VentaRepository {
  VentaRepositoryImpl({required VentaDataSource dataSource})
      : _dataSource = dataSource;

  final VentaDataSource _dataSource;

  @override
  Future<List<Venta>> historial() async =>
      (await _dataSource.historial()).map((dto) => dto.venta).toList();

  @override
  Future<List<ClienteVenta>> buscarClientes(String query) async =>
      _dataSource.buscarClientes(query);

  @override
  Future<Venta> crear({
    required List<Map<String, int>> items,
    required MetodoPago metodoPago,
    required bool credito,
    int? clienteId,
    DateTime? fechaPagoEsperada,
    double? montoInicial,
  }) async =>
      (await _dataSource.crear(
        items: items,
        metodoPago: metodoPago,
        credito: credito,
        clienteId: clienteId,
        fechaPagoEsperada: fechaPagoEsperada,
        montoInicial: montoInicial,
      ))
          .venta;

  @override
  Future<Venta> registrarAbono({
    required int ventaId,
    required double monto,
    required MetodoPago metodoPago,
    required bool liquidar,
  }) async =>
      (await _dataSource.registrarAbono(
        ventaId: ventaId,
        monto: monto,
        metodoPago: metodoPago,
        liquidar: liquidar,
      ))
          .venta;

  @override
  Future<Venta> anular({required int ventaId, required String motivo}) async =>
      (await _dataSource.anular(ventaId: ventaId, motivo: motivo)).venta;
}
