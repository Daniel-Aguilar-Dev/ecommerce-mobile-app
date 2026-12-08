class AuthUser {
  const AuthUser({
    required this.id,
    this.nombre,
    this.apellidos,
    required this.correo,
    this.telefono,
    required this.rol,
  });

  final int id;
  final String? nombre;
  final String? apellidos;
  final String correo;
  final String? telefono;
  final String rol;
}
