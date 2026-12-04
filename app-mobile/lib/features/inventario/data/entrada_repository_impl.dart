import '../domain/entrada.dart';
import '../domain/entrada_repository.dart';
import 'domain/entrada_dto.dart';
import 'entrada_data_source.dart';

class EntradaRepositoryImpl implements EntradaRepository {
  const EntradaRepositoryImpl({required EntradaDataSource dataSource})
    : _dataSource = dataSource;

  final EntradaDataSource _dataSource;

  @override
  Future<Entrada> registrar({
    required int productoId,
    required int cantidad,
    required double precioCompra,
    required double precioVenta,
    required String proveedor,
    required DateTime fecha,
  }) async => (await _dataSource.registrar(
    productoId: productoId,
    cantidad: cantidad,
    precioCompra: precioCompra,
    precioVenta: precioVenta,
    proveedor: proveedor,
    fecha: fecha,
  )).toDomain();

  @override
  Future<List<Entrada>> historialProducto(
    int productoId, {
    DateTime? desde,
    DateTime? hasta,
  }) async =>
      (await _dataSource.historialProducto(productoId, desde: desde, hasta: hasta))
          .map((EntradaDto entrada) => entrada.toDomain())
          .toList();
}
