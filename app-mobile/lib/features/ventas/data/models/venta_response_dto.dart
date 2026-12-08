import 'package:ecommerce_app/features/ventas/domain/venta.dart';
import 'package:ecommerce_app/ventas/domain/metodo_pago.dart';

class VentaResponseDto {
  const VentaResponseDto(this.venta);

  final Venta venta;

  factory VentaResponseDto.fromJson(Map<String, dynamic> json) {
    final detallesRaw = json['detalles'];
    final pagosRaw = json['pagos'];
    return VentaResponseDto(Venta(
      id: _toInt(json['id']),
      pedidoId: _toNullableInt(json['pedidoId']),
      fechaVenta: _toDate(json['fechaVenta']) ?? DateTime.now(),
      responsable: json['responsable'] as String? ?? 'Personal',
      clienteId: _toNullableInt(json['clienteId']),
      cliente: json['cliente'] as String?,
      credito: json['credito'] as bool? ?? false,
      fechaPagoEsperada: _toDate(json['fechaPagoEsperada']),
      estado: json['estado'] == 'ANULADA'
          ? EstadoVenta.anulada
          : EstadoVenta.vigente,
      motivoAnulacion: json['motivoAnulacion'] as String?,
      fechaAnulacion: _toDate(json['fechaAnulacion']),
      total: _toDouble(json['total']),
      saldoPendiente: _toDouble(json['saldoPendiente']),
      utilidad: _toDouble(json['utilidad']),
      detalles: detallesRaw is List
          ? detallesRaw.map((item) => _detalle(_asMap(item))).toList()
          : const [],
      pagos: pagosRaw is List
          ? pagosRaw.map((item) => _pago(_asMap(item))).toList()
          : const [],
    ));
  }

  static DetalleVenta _detalle(Map<String, dynamic> json) => DetalleVenta(
        productoId: _toInt(json['productoId']),
        productoNombre: json['productoNombre'] as String? ?? 'Producto',
        cantidad: _toInt(json['cantidad']),
        precioUnitario: _toDouble(json['precioUnitario']),
        subtotal: _toDouble(json['subtotal']),
      );

  static PagoVenta _pago(Map<String, dynamic> json) => PagoVenta(
        id: _toInt(json['id']),
        monto: _toDouble(json['monto']),
        metodo: MetodoPago.fromJson(json['metodo'] as String),
        fechaPago: _toDate(json['fechaPago']) ?? DateTime.now(),
      );

  static Map<String, dynamic> _asMap(dynamic value) => value is Map
      ? Map<String, dynamic>.from(value)
      : <String, dynamic>{};

  static int _toInt(dynamic value) => value is num ? value.toInt() : 0;
  static int? _toNullableInt(dynamic value) =>
      value is num ? value.toInt() : null;
  static double _toDouble(dynamic value) =>
      value is num ? value.toDouble() : 0;

  static DateTime? _toDate(dynamic value) {
    if (value is String) {
      final fechaLocal = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(value);
      if (fechaLocal != null) {
        return DateTime(
          int.parse(fechaLocal.group(1)!),
          int.parse(fechaLocal.group(2)!),
          int.parse(fechaLocal.group(3)!),
        );
      }
      return DateTime.tryParse(value);
    }
    if (value is num) {
      return DateTime.fromMillisecondsSinceEpoch(value.toInt());
    }
    return null;
  }
}
