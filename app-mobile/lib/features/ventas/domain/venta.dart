import 'package:ecommerce_app/ventas/domain/metodo_pago.dart';

enum EstadoPagoVenta { pendiente, parcial, pagada }
enum EstadoVenta { vigente, anulada }

class Venta {
  const Venta({
    required this.id,
    required this.fechaVenta,
    required this.responsable,
    required this.total,
    required this.saldoPendiente,
    required this.utilidad,
    required this.credito,
    required this.detalles,
    required this.pagos,
    this.pedidoId,
    this.clienteId,
    this.cliente,
    this.fechaPagoEsperada,
    this.estado = EstadoVenta.vigente,
    this.motivoAnulacion,
    this.fechaAnulacion,
  });

  final int id;
  final int? pedidoId;
  final DateTime fechaVenta;
  final String responsable;
  final int? clienteId;
  final String? cliente;
  final bool credito;
  final DateTime? fechaPagoEsperada;
  final EstadoVenta estado;
  final String? motivoAnulacion;
  final DateTime? fechaAnulacion;
  final double total;
  final double saldoPendiente;
  final double utilidad;
  final List<DetalleVenta> detalles;
  final List<PagoVenta> pagos;

  double get pagado => total - saldoPendiente;

  EstadoPagoVenta get estadoPago {
    if (saldoPendiente <= 0) return EstadoPagoVenta.pagada;
    if (pagado > 0) return EstadoPagoVenta.parcial;
    return EstadoPagoVenta.pendiente;
  }

  bool get estaAnulada => estado == EstadoVenta.anulada;
}

class DetalleVenta {
  const DetalleVenta({
    required this.productoId,
    required this.productoNombre,
    required this.cantidad,
    required this.precioUnitario,
    required this.subtotal,
  });

  final int productoId;
  final String productoNombre;
  final int cantidad;
  final double precioUnitario;
  final double subtotal;
}

class PagoVenta {
  const PagoVenta({
    required this.id,
    required this.monto,
    required this.metodo,
    required this.fechaPago,
  });

  final int id;
  final double monto;
  final MetodoPago metodo;
  final DateTime fechaPago;
}

class ClienteVenta {
  const ClienteVenta({required this.id, required this.nombre, required this.correo});

  final int id;
  final String nombre;
  final String correo;
}
