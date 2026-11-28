import '../domain/salida_repository.dart';
import 'salida_data_source.dart';

class SalidaRepositoryImpl implements SalidaRepository {
  const SalidaRepositoryImpl({required SalidaDataSource dataSource}) : _dataSource = dataSource;
  final SalidaDataSource _dataSource;
  @override
  Future<void> registrar({required int productoId, required int cantidad, required String motivo, String? observaciones}) =>
      _dataSource.registrar(productoId: productoId, cantidad: cantidad, motivo: motivo, observaciones: observaciones);
}
