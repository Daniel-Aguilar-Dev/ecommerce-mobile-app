import '../soporte/escenario.dart';

void main() {
  // CP-034. La eliminación aceptada devuelve true. Los rechazos por movimientos asociados y falta de permiso devuelven false y conservan el mensaje.
  test(
    'HU-2.7 Eliminar producto | CP-034: La eliminación aceptada devuelve true',
    () async {
      final e = Escenario();
      addTearDown(e.cerrar);
      e.ok(
        'DELETE',
        '/api/v1/productos/8',
        null,
        mensaje: 'Producto eliminado correctamente',
      );
      expect(await e.productoVM.borrar(8), isTrue);
      e.error(
        'DELETE',
        '/api/v1/productos/8',
        'Debe descontinuarse porque tiene movimientos',
      );
      expect(await e.productoVM.borrar(8), isFalse);
      e.error('DELETE', '/api/v1/productos/8', 'Acceso denegado', status: 403);
      expect(await e.productoVM.borrar(8), isFalse);
    },
  );
}
