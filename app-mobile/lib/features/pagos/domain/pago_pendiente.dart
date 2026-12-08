import 'package:ecommerce_app/ventas/domain/metodo_pago.dart';

class PagoPendiente {
  const PagoPendiente({
    required this.ventaId,
    required this.clienteId,
    required this.cliente,
    required this.fechaVenta,
    required this.total,
    required this.montoPagado,
    required this.saldoPendiente,
    required this.historial,
    this.fechaPagoEsperada,
  });

  final int ventaId;
  final int clienteId;
  final String cliente;
  final DateTime fechaVenta;
  final DateTime? fechaPagoEsperada;
  final double total;
  final double montoPagado;
  final double saldoPendiente;
  final List<AbonoPago> historial;
}

class AbonoPago {
  const AbonoPago({required this.id, required this.monto, required this.metodo,
    required this.fecha, this.registradoPorId, this.registradoPor});
  final int id;
  final double monto;
  final MetodoPago metodo;
  final DateTime fecha;
  final int? registradoPorId;
  final String? registradoPor;
}
