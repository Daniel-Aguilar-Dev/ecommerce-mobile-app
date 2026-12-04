import '../soporte/escenario.dart';

void main() {
  // CP-077. Al quitar un producto de un carrito con dos productos se conserva el restante y el total se recalcula.
  test('HU-5.4 Remover producto del carrito | CP-077: Al quitar un producto de un carrito con dos productos se conserva el restante y el total se recalcula', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    final otro = Carrito.fromJson({
      'cantidad': 1,
      'items': [
        {
          'cantidad': 1,
          'producto': publicoJson(id: 9, nombre: 'Jugo', precio: 10),
        },
      ],
    }).items.single.producto;
    e.carrito.carritoDatasource.agregarAlCarrito(e.publico, 2);
    e.carrito.carritoDatasource.agregarAlCarrito(otro, 1);
    e.carrito.removerDelCarrito(e.publico);
    expect(e.carrito.obtenerCarrito().items.single.producto.id, 9);
    expect(e.carrito.obtenerCarrito().total, 10);
  });
}
