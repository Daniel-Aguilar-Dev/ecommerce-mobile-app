import '../../domain/entrada.dart';

class EntradaDto {
  const EntradaDto({
    required this.id,
    required this.fecha,
    required this.proveedor,
    required this.usuarioResponsable,
    required this.detalles,
  });

  final int id;
  final DateTime fecha;
  final String proveedor;
  final String usuarioResponsable;
  final List<DetalleEntradaDto> detalles;

  factory EntradaDto.fromJson(Map<String, dynamic> json) => EntradaDto(
    id: json['id'] as int,
    fecha: DateTime.parse(json['fecha'] as String),
    proveedor: json['proveedor'] as String? ?? '',
    usuarioResponsable: json['usuarioResponsable'] as String? ?? '',
    detalles: (json['detalles'] as List? ?? const [])
        .map((item) => DetalleEntradaDto.fromJson(item as Map<String, dynamic>))
        .toList(),
  );

  Entrada toDomain() => Entrada(
    id: id,
    fecha: fecha,
    proveedor: proveedor,
    usuarioResponsable: usuarioResponsable,
    detalles: detalles.map((item) => item.toDomain()).toList(),
  );
}

class DetalleEntradaDto {
  const DetalleEntradaDto({
    required this.id,
    required this.productoId,
    required this.productoNombre,
    required this.cantidad,
    required this.precioUnitario,
    required this.precioVenta,
  });

  final int id;
  final int productoId;
  final String productoNombre;
  final int cantidad;
  final double precioUnitario;
  final double precioVenta;

  factory DetalleEntradaDto.fromJson(Map<String, dynamic> json) => DetalleEntradaDto(
    id: json['id'] as int? ?? 0,
    productoId: json['productoId'] as int,
    productoNombre: json['productoNombre'] as String? ?? '',
    cantidad: json['cantidad'] as int,
    precioUnitario: (json['precioUnitario'] as num).toDouble(),
    precioVenta: (json['precioVenta'] as num?)?.toDouble() ?? 0,
  );

  DetalleEntrada toDomain() => DetalleEntrada(
    id: id,
    productoId: productoId,
    productoNombre: productoNombre,
    cantidad: cantidad,
    precioUnitario: precioUnitario,
    precioVenta: precioVenta,
  );
}
