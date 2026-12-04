import '../soporte/escenario.dart';

void main() {
  // CP-004. Las operaciones de crear, desactivar y cambiar rol propagan el rechazo HTTP 403 al ViewModel y devuelven false.
  test('HU-1.2 Gestionar usuarios internos (ADMIN/EMPLEADO) | CP-004: Las operaciones de crear, desactivar y cambiar rol propagan el rechazo HTTP 403 al ViewModel y devuelven false', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    final vm = UsuariosViewModel(source: e.usuarios);
    addTearDown(vm.dispose);
    e.error('POST', '/api/v1/usuarios', 'Acceso denegado', status: 403);
    e.error(
      'PATCH',
      '/api/v1/usuarios/2/estado',
      'Acceso denegado',
      status: 403,
    );
    e.error('PATCH', '/api/v1/usuarios/2/rol', 'Acceso denegado', status: 403);
    expect(await vm.crear({'nombre': 'Empleado'}), isFalse);
    expect(await vm.cambiarEstado(2, false), isFalse);
    expect(await vm.cambiarRol(2, 'ADMINISTRADOR'), isFalse);
    expect(vm.error, contains('Acceso denegado'));
  });
}
