import 'package:ecommerce_app/features/ventas/domain/venta.dart';
import 'package:ecommerce_app/ventas/domain/metodo_pago.dart';

abstract interface class VentaRepository {
  Future<List<Venta>> historial();
  Future<List<ClienteVenta>> buscarClientes(String query);
  Future<Venta> crear({
    required List<Map<String, int>> items,
    required MetodoPago metodoPago,
    required bool credito,
    int? clienteId,
    DateTime? fechaPagoEsperada,
    double? montoInicial,
  });
  Future<Venta> registrarAbono({
    required int ventaId,
    required double monto,
    required MetodoPago metodoPago,
    required bool liquidar,
  });
  Future<Venta> anular({required int ventaId, required String motivo});
}
