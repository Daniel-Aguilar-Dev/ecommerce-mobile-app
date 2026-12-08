import 'entrada.dart';

abstract interface class EntradaRepository {
  Future<Entrada> registrar({
    required int productoId,
    required int cantidad,
    required double precioCompra,
    required double precioVenta,
    required String proveedor,
    required DateTime fecha,
  });

  Future<List<Entrada>> historialProducto(
    int productoId, {
    DateTime? desde,
    DateTime? hasta,
  });
}
