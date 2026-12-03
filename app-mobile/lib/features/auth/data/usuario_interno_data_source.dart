import 'package:ecommerce_app/core/network/api_exception.dart';
import 'package:ecommerce_app/core/network/authenticated_api_client.dart';
import '../domain/usuario_interno.dart';

class UsuarioInternoDataSource {
  UsuarioInternoDataSource({required AuthenticatedApiClient api}) : _api = api;
  final AuthenticatedApiClient _api;
  static const _path = '/api/v1/usuarios';

  Future<List<UsuarioInterno>> listar({String query = ''}) async {
    final response = await _api.getJson('$_path?query=${Uri.encodeQueryComponent(query)}');
    _check(response);
    final rows = response['data'];
    if (rows is! List) throw const RespuestaInvalida(message: 'La lista de usuarios no es válida');
    return rows.map((e) { final j = Map<String, dynamic>.from(e as Map); return UsuarioInterno(id: (j['id'] as num).toInt(), nombre: j['nombre'] as String, apellidos: j['apellidos'] as String, correo: j['correo'] as String, telefono: j['telefono'] as String, rol: j['rol'] as String, activo: j['activo'] as bool); }).toList();
  }

  Future<void> crear(Map<String, Object?> body) async => _check(await _api.postJson(_path, body: body));
  Future<void> estado(int id, bool activo) async => _check(await _api.requestJson('PATCH', '$_path/$id/estado', body: {'activo': activo}));
  Future<void> rol(int id, String rol) async => _check(await _api.requestJson('PATCH', '$_path/$id/rol', body: {'rol': rol}));

  void _check(Map<String, dynamic> response) {
    if (response['success'] == true) return;
    throw RespuestaInvalida(message: response['message'] as String? ?? 'No fue posible administrar el usuario');
  }
}
