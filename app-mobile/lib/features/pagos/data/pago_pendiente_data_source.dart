import 'package:ecommerce_app/core/network/api_exception.dart';
import 'package:ecommerce_app/core/network/authenticated_api_client.dart';
import 'package:ecommerce_app/features/pagos/domain/pago_pendiente.dart';
import 'package:ecommerce_app/ventas/domain/metodo_pago.dart';

class PagoPendienteDataSource {
  PagoPendienteDataSource({required AuthenticatedApiClient apiClient}) : _api = apiClient;
  final AuthenticatedApiClient _api;
  static const _path = '/api/v1/pagos';

  Future<List<PagoPendiente>> listar({bool cliente = false, int? clienteId,
      DateTime? desde, DateTime? hasta}) async {
    final query = <String, String>{
      if (clienteId != null) 'clienteId': '$clienteId',
      if (desde != null) 'fechaDesde': _date(desde),
      if (hasta != null) 'fechaHasta': _date(hasta),
    };
    final path = cliente ? '$_path/mis-pendientes' : '$_path/pendientes';
    final response = await _api.getJson('$path?${Uri(queryParameters: query).query}');
    _check(response);
    final rows = response['data'];
    if (rows is! List) throw const RespuestaInvalida(message: 'La lista de pagos no es válida');
    return rows.map((row) => _parse(Map<String, dynamic>.from(row as Map))).toList();
  }

  Future<void> abonar({required int ventaId, required double monto,
      required MetodoPago metodo, required bool liquidar}) async {
    final response = await _api.postJson('/api/v1/ventas/$ventaId/abonos', body: {
      'monto': monto, 'metodoPago': metodo.name, 'liquidar': liquidar,
    });
    _check(response);
  }

  PagoPendiente _parse(Map<String, dynamic> json) {
    final raw = json['historial'];
    final historial = raw is List ? raw.map((item) {
      final pago = Map<String, dynamic>.from(item as Map);
      return AbonoPago(
        id: _int(pago['id']), monto: _double(pago['monto']),
        metodo: MetodoPago.fromJson(pago['metodo'] as String),
        fecha: DateTime.tryParse('${pago['fechaPago']}') ?? DateTime.now(),
        registradoPorId: pago['registradoPorId'] == null ? null : _int(pago['registradoPorId']),
        registradoPor: pago['registradoPor'] as String?,
      );
    }).toList() : <AbonoPago>[];
    return PagoPendiente(
      ventaId: _int(json['ventaId']), clienteId: _int(json['clienteId']),
      cliente: json['cliente'] as String? ?? 'Cliente',
      fechaVenta: DateTime.tryParse('${json['fechaVenta']}') ?? DateTime.now(),
      fechaPagoEsperada: json['fechaPagoEsperada'] == null ? null : DateTime.tryParse('${json['fechaPagoEsperada']}'),
      total: _double(json['total']), montoPagado: _double(json['montoPagado']),
      saldoPendiente: _double(json['saldoPendiente']), historial: historial,
    );
  }

  void _check(Map<String, dynamic> response) {
    if (response['success'] == true) return;
    throw RespuestaInvalida(message: response['message'] as String? ?? 'No fue posible consultar los pagos');
  }

  int _int(dynamic value) => value is num ? value.toInt() : 0;
  double _double(dynamic value) => value is num ? value.toDouble() : 0;
  String _date(DateTime value) => '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';
}
