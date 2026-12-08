import 'package:flutter/foundation.dart';
import '../data/usuario_interno_data_source.dart';
import '../domain/usuario_interno.dart';

class UsuariosViewModel extends ChangeNotifier {
  UsuariosViewModel({required UsuarioInternoDataSource source}) : _source = source;
  final UsuarioInternoDataSource _source;
  List<UsuarioInterno> usuarios = [];
  bool loading = false;
  String? error;

  Future<void> cargar({String query = ''}) async {
    loading = true; error = null; notifyListeners();
    try { usuarios = await _source.listar(query: query); }
    catch (e) { error = e.toString().replaceFirst('Exception: ', ''); }
    finally { loading = false; notifyListeners(); }
  }

  Future<bool> crear(Map<String, Object?> body) => _operar(() => _source.crear(body));
  Future<bool> cambiarEstado(int id, bool activo) => _operar(() => _source.estado(id, activo));
  Future<bool> cambiarRol(int id, String rol) => _operar(() => _source.rol(id, rol));

  Future<bool> _operar(Future<void> Function() action) async {
    loading = true; error = null; notifyListeners();
    try { await action(); await cargar(); return true; }
    catch (e) { error = e.toString().replaceFirst('Exception: ', ''); return false; }
    finally { loading = false; notifyListeners(); }
  }
}
