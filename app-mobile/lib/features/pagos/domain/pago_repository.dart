import 'package:ecommerce_app/features/pagos/domain/pago_pendiente.dart';
import 'package:ecommerce_app/ventas/domain/metodo_pago.dart';

abstract interface class PagoRepository {
  Future<List<PagoPendiente>> listar({required bool cliente, int? clienteId, DateTime? desde, DateTime? hasta});
  Future<void> abonar({required int ventaId, required double monto, required MetodoPago metodo, required bool liquidar});
}
