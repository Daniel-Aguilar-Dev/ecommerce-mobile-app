import '../soporte/escenario.dart';

void main() {
  // CP-071. Los subtotales son precio por cantidad; el total suma las líneas. La actualización consulta nuevamente los productos y la validación consulta el stock del carrito.
  test('HU-5.2 Consultar mi carrito de compras | CP-071: Los subtotales son precio por cantidad', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    final c = Carrito(
      items: [CarritoItem(producto: e.publico, cantidad: 2)],
      cantidad: 2,
    );
    expect(c.items.single.subtotal, 44);
    expect(c.total, 44);
    expect(await e.carrito.actualizarCarritoDesdeServidor(c), isEmpty);
    expect(await e.carrito.checarStockCarrito(c), isEmpty);
    expect(
      e.solicitudes.map((r) => r.url.path),
      contains('/api/v1/productos/public/validar/carrito'),
    );
  });
}
