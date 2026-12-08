import '../soporte/escenario.dart';

void main() {
  // CP-080. La validación del carrito distingue disponibilidad insuficiente de una respuesta válida. La falta de autenticación rechazada al crear pedido no produce éxito.
  test('HU-5.5 Confirmar carrito | CP-080: La validación del carrito distingue disponibilidad insuficiente de una respuesta válida', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    final c = Carrito(
      items: [CarritoItem(producto: e.publico, cantidad: 2)],
      cantidad: 2,
    );
    e.ok('POST', '/api/v1/productos/public/validar/carrito', [
      {
        'productoId': 8,
        'nombre': 'Coca-Cola 600 ml',
        'solicitado': 2,
        'disponible': 1,
        'suficiente': false,
        'motivo': 'Stock insuficiente',
      },
    ]);
    expect(await e.carrito.checarStockCarrito(c), isNotEmpty);
    e.error('POST', '/api/v1/pedidos', 'Acceso denegado', status: 403);
    expect(await e.pedidoVM.crear(c), isNull);
    expect(e.pedidoVM.successMessage, isNull);
  });
}
