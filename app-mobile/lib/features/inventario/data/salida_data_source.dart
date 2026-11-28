import 'package:ecommerce_app/core/network/authenticated_api_client.dart';

class SalidaDataSource {
  SalidaDataSource({required AuthenticatedApiClient apiClient}) : _apiClient = apiClient;
  final AuthenticatedApiClient _apiClient;

  Future<void> registrar({required int productoId, required int cantidad, required String motivo, String? observaciones}) async {
    final response = await _apiClient.postJson('/api/v1/salidas', body: {
      'productoId': productoId,
      'cantidad': cantidad,
      'motivo': motivo,
      if (observaciones != null && observaciones.trim().isNotEmpty) 'observaciones': observaciones.trim(),
    });
    if (response['success'] != true) throw StateError(response['message']?.toString() ?? 'No fue posible registrar la merma');
  }
}
