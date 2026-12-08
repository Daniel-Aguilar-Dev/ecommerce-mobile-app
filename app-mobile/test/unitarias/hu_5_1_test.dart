import '../soporte/escenario.dart';

void main() {
  // CP-068. Se agrega una unidad con stock disponible. Con disponibilidad 5, pedir 6 no agrega; un producto agotado tampoco se agrega.
  test('HU-5.1 Agregar producto al carrito | CP-068: Se agrega una unidad con stock disponible', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    await e.carrito.agregarAlCarrito(e.publico, 1);
    expect(e.carrito.obtenerCarrito().cantidad, 1);
    e.carrito.vaciarCarrito();
    e.ok('POST', '/api/v1/productos/public/validar/producto/8', 5);
    await e.carrito.agregarAlCarrito(e.publico, 6);
    expect(e.carrito.obtenerCarrito().estaVacio, isTrue);
    e.ok('POST', '/api/v1/productos/public/validar/producto/8', 0);
    await e.carrito.agregarUnoAlCarrito(e.publico);
    expect(e.carrito.obtenerCarrito().estaVacio, isTrue);
  });
}
