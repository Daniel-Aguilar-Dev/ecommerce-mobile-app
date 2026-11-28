abstract interface class SalidaRepository {
  Future<void> registrar({required int productoId, required int cantidad, required String motivo, String? observaciones});
}
