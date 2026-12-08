import 'package:ecommerce_app/core/network/api_exception.dart';
import 'package:ecommerce_app/core/network/authenticated_api_client.dart';
import '../domain/dashboard_reporte.dart';

class DashboardDataSource {
  DashboardDataSource({required AuthenticatedApiClient api}) : _api = api;
  final AuthenticatedApiClient _api;

  Future<DashboardReporte> cargar({required PeriodoReporte periodo, required DateTime referencia}) async {
    final fecha = '${referencia.year.toString().padLeft(4, '0')}-${referencia.month.toString().padLeft(2, '0')}-${referencia.day.toString().padLeft(2, '0')}';
    final response = await _api.getJson('/api/v1/reportes/dashboard?periodo=${periodo.api}&fechaReferencia=$fecha');
    if (response['success'] != true) {
      throw RespuestaInvalida(message: response['message'] as String? ?? 'No fue posible cargar el dashboard');
    }
    final data = response['data'];
    if (data is! Map) throw const RespuestaInvalida(message: 'La respuesta del dashboard no es válida');
    final json = Map<String, dynamic>.from(data);
    final stock = json['stockBajo'] as List? ?? const [];
    final adeudos = json['adeudosPorCliente'] as List? ?? const [];
    return DashboardReporte(
      fechaInicio: DateTime.parse(json['fechaInicio'] as String),
      fechaFin: DateTime.parse(json['fechaFin'] as String),
      ingresosVentas: _num(json['ingresosVentas']),
      comprasMercancia: _num(json['comprasMercancia']),
      costoMercanciaVendida: _num(json['costoMercanciaVendida']),
      perdidasMermas: _num(json['perdidasMermas']),
      utilidadEstimada: _num(json['utilidadEstimada']),
      stockBajo: stock.map((e) { final m = Map<String, dynamic>.from(e as Map); return StockBajoReporte(nombre: m['nombre'] as String? ?? 'Producto', actual: _int(m['stockActual']), minimo: _int(m['stockMinimo'])); }).toList(),
      totalAdeudos: _num(json['totalAdeudos']),
      adeudosPorCliente: adeudos.map((e) { final m = Map<String, dynamic>.from(e as Map); return AdeudoClienteReporte(cliente: m['cliente'] as String? ?? 'Cliente', monto: _num(m['montoPendiente']), fechaPagoEsperada: m['fechaPagoEsperada'] == null ? null : DateTime.tryParse(m['fechaPagoEsperada'] as String)); }).toList(),
    );
  }

  double _num(dynamic value) => value is num ? value.toDouble() : 0;
  int _int(dynamic value) => value is num ? value.toInt() : 0;
}
