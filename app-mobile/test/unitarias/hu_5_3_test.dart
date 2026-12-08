import '../soporte/escenario.dart';

void main() {
  // CP-074. copyWith cambia la cantidad y recalcula el subtotal manteniendo el producto. La comprobación de stock permite detectar una cantidad mayor a la disponible.
  test('HU-5.3 Ajustar cantidad de unidades de un producto | CP-074: copyWith cambia la cantidad y recalcula el subtotal manteniendo el producto', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    final item = CarritoItem(producto: e.publico, cantidad: 1);
    final actualizado = item.copyWith(cantidad: 2);
    expect(actualizado.producto.id, item.producto.id);
    expect(actualizado.subtotal, 44);
    e.ok('POST', '/api/v1/productos/public/validar/producto/8', 1);
    expect(await e.carrito.checarStock(e.publico, 2), 1);
  });
}
