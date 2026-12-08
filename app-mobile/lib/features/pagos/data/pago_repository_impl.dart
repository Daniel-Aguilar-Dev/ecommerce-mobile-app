import 'package:ecommerce_app/features/pagos/data/pago_pendiente_data_source.dart';
import 'package:ecommerce_app/features/pagos/domain/pago_pendiente.dart';
import 'package:ecommerce_app/features/pagos/domain/pago_repository.dart';
import 'package:ecommerce_app/ventas/domain/metodo_pago.dart';

class PagoRepositoryImpl implements PagoRepository {
  PagoRepositoryImpl({required PagoPendienteDataSource dataSource}) : _dataSource = dataSource;
  final PagoPendienteDataSource _dataSource;

  @override
  Future<List<PagoPendiente>> listar({required bool cliente, int? clienteId, DateTime? desde, DateTime? hasta}) =>
      _dataSource.listar(cliente: cliente, clienteId: clienteId, desde: desde, hasta: hasta);

  @override
  Future<void> abonar({required int ventaId, required double monto, required MetodoPago metodo, required bool liquidar}) =>
      _dataSource.abonar(ventaId: ventaId, monto: monto, metodo: metodo, liquidar: liquidar);
}
