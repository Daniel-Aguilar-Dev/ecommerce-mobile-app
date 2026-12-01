class Entrada {
  const Entrada({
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
  final List<DetalleEntrada> detalles;
}

class DetalleEntrada {
  const DetalleEntrada({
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
}
