import 'package:ecommerce_app/core/network/api_exception.dart';
import 'package:ecommerce_app/core/network/authenticated_api_client.dart';

import 'domain/entrada_dto.dart';

class EntradaDataSource {
  EntradaDataSource({required AuthenticatedApiClient apiClient})
    : _apiClient = apiClient;

  final AuthenticatedApiClient _apiClient;
  static const _path = '/api/v1/entradas';

  Future<EntradaDto> registrar({
    required int productoId,
    required int cantidad,
    required double precioCompra,
    required double precioVenta,
    required String proveedor,
    required DateTime fecha,
  }) async {
    final json = await _apiClient.postJson(
      _path,
      body: {
        'fechaEntrada': fecha.toIso8601String(),
        'proveedor': proveedor,
        'detalles': [
          {
            'productoId': productoId,
            'cantidad': cantidad,
            'precioUnitario': precioCompra,
            'precioVenta': precioVenta,
          },
        ],
      },
    );
    return _data(json, 'No fue posible registrar la entrada');
  }

  Future<List<EntradaDto>> historialProducto(
    int productoId, {
    DateTime? desde,
    DateTime? hasta,
  }) async {
    final query = <String, String>{
      'productoId': '$productoId',
      if (desde != null) 'fechaInicio': _fechaHora(desde, inicio: true),
      if (hasta != null) 'fechaFin': _fechaHora(hasta, inicio: false),
    };
    final json = await _apiClient.getJson(
      '$_path?${Uri(queryParameters: query).query}',
    );
    if (json['success'] != true || json['data'] is! List) {
      throw RespuestaInvalida(
        message: _message(json, 'No fue posible consultar el historial'),
      );
    }
    return (json['data'] as List)
        .map((item) => EntradaDto.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  EntradaDto _data(Map<String, dynamic> json, String fallback) {
    if (json['success'] != true || json['data'] is! Map<String, dynamic>) {
      throw RespuestaInvalida(message: _message(json, fallback));
    }
    return EntradaDto.fromJson(json['data'] as Map<String, dynamic>);
  }

  String _message(Map<String, dynamic> json, String fallback) =>
      json['message'] is String ? json['message'] as String : fallback;

  String _fechaHora(DateTime fecha, {required bool inicio}) =>
      '${fecha.year.toString().padLeft(4, '0')}-'
      '${fecha.month.toString().padLeft(2, '0')}-'
      '${fecha.day.toString().padLeft(2, '0')}T'
      '${inicio ? '00:00:00' : '23:59:59.999999999'}';
}
