import '../soporte/escenario.dart';

void main() {
  // CP-022. El DTO público conserva Agotado y stock 0. El DTO interno conserva stock actual, mínimo y reservado para la vista del personal.
  test('HU-2.3 Consultar detalle de un producto | CP-022: El DTO público conserva Agotado y stock 0', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    e.ok('GET', '/api/v1/productos/public/8', publicoJson(stock: 0));
    final publico = await e.productos.unoPublicoPorId(8);
    expect(publico.stock, 0);
    expect(publico.estadoStock, 'Agotado');
    final interno = await e.productos.unoPorId(8);
    expect(interno.stockActual, 20);
    expect(interno.stockMinimo, 5);
    expect(interno.stockReservado, 0);
  });
}
