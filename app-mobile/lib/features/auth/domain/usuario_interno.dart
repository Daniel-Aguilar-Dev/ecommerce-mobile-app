class UsuarioInterno {
  const UsuarioInterno({required this.id, required this.nombre, required this.apellidos, required this.correo, required this.telefono, required this.rol, required this.activo});
  final int id;
  final String nombre;
  final String apellidos;
  final String correo;
  final String telefono;
  final String rol;
  final bool activo;
}
