import 'package:ecommerce_app/core/network/api_exception.dart';
import 'package:ecommerce_app/core/network/authenticated_api_client.dart';
import 'package:ecommerce_app/features/ventas/data/models/venta_response_dto.dart';
import 'package:ecommerce_app/features/ventas/domain/venta.dart';
import 'package:ecommerce_app/ventas/domain/metodo_pago.dart';

class VentaDataSource {
  VentaDataSource({required AuthenticatedApiClient apiClient})
      : _apiClient = apiClient;

  final AuthenticatedApiClient _apiClient;
  static const _path = '/api/v1/ventas';

  Future<List<VentaResponseDto>> historial() async {
    final response = await _apiClient.getJson(_path);
    _validar(response);
    final data = response['data'];
    if (data is! List) {
      throw const RespuestaInvalida(
        message: 'El historial de ventas tiene un formato inválido',
      );
    }
    return data
        .map((item) => VentaResponseDto.fromJson(_asMap(item)))
        .toList();
  }

  Future<List<ClienteVenta>> buscarClientes(String query) async {
    final response = await _apiClient.getJson(
      '$_path/clientes?${Uri(queryParameters: {'query': query}).query}',
    );
    _validar(response);
    final data = response['data'];
    if (data is! List) {
      throw const RespuestaInvalida(
        message: 'La lista de clientes tiene un formato inválido',
      );
    }
    return data
        .map((item) {
          final json = _asMap(item);
          return ClienteVenta(
            id: json['id'] as int,
            nombre: json['nombre'] as String? ?? 'Cliente',
            correo: json['correo'] as String? ?? '',
          );
        })
        .toList();
  }

  Future<VentaResponseDto> crear({
    required List<Map<String, int>> items,
    required MetodoPago metodoPago,
    required bool credito,
    int? clienteId,
    DateTime? fechaPagoEsperada,
    double? montoInicial,
  }) async {
    final response = await _apiClient.postJson(_path, body: {
      'items': items,
      'metodoPago': metodoPago.name,
      'credito': credito,
      if (credito) 'clienteId': clienteId,
      if (credito && fechaPagoEsperada != null)
        'fechaPagoEsperada': _fecha(fechaPagoEsperada),
      if (credito && montoInicial != null) 'montoInicial': montoInicial,
    });
    return _parse(response);
  }

  Future<VentaResponseDto> registrarAbono({
    required int ventaId,
    required double monto,
    required MetodoPago metodoPago,
    required bool liquidar,
  }) async {
    final response = await _apiClient.postJson(
      '$_path/$ventaId/abonos',
      body: {
        'monto': monto,
        'metodoPago': metodoPago.name,
        'liquidar': liquidar,
      },
    );
    return _parse(response);
  }

  Future<VentaResponseDto> anular({
    required int ventaId,
    required String motivo,
  }) async {
    final response = await _apiClient.requestJson(
      'PATCH',
      '$_path/$ventaId/anular',
      body: {'motivo': motivo},
    );
    return _parse(response);
  }

  VentaResponseDto _parse(Map<String, dynamic> response) {
    _validar(response);
    final data = response['data'];
    if (data is! Map) {
      throw const RespuestaInvalida(
        message: 'La respuesta de venta tiene un formato inválido',
      );
    }
    return VentaResponseDto.fromJson(Map<String, dynamic>.from(data));
  }

  void _validar(Map<String, dynamic> response) {
    if (response['success'] == true) return;
    final message = response['message'];
    throw RespuestaInvalida(
      message: message is String ? message : 'No fue posible procesar la venta',
    );
  }

  Map<String, dynamic> _asMap(dynamic value) => value is Map
      ? Map<String, dynamic>.from(value)
      : <String, dynamic>{};

  String _fecha(DateTime fecha) =>
      '${fecha.year.toString().padLeft(4, '0')}-'
      '${fecha.month.toString().padLeft(2, '0')}-'
      '${fecha.day.toString().padLeft(2, '0')}';
}
