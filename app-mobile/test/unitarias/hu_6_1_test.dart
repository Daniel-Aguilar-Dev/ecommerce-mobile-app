import '../soporte/escenario.dart';

void main() {
  // CP-083. El DTO del pedido conserva dos unidades a precio 22.00, total 44.00 y estado Pendiente.
  test('HU-6.1 Generar pedido | CP-083: El DTO del pedido conserva dos unidades a precio 22.00, total 44.00 y estado Pendiente', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    final pedido = PedidoResponseDto.fromJson(pedidoJson()).pedido;
    expect(pedido.estado, PedidoEstado.PED_PENDIENTE);
    expect(pedido.carrito.single.cantidad, 2);
    expect(pedido.carrito.single.precioUnitario, 22);
    expect(pedido.costo, 44);
    // Contrato vigente de POST /pedidos: el DTO prepara campos primitivos
    // requeridos por Jackson en lugar de enviar el JSON local de Hive.
    final c = Carrito(
      items: [CarritoItem(producto: e.publico, cantidad: 2)],
      cantidad: 2,
    );
    final body = PedidoRequestDto(carrito: c).toJson();
    final producto =
        (((body['carrito'] as Map)['items'] as List).single as Map)['producto']
            as Map;
    expect(producto['id'], 8);
    expect(producto['precioVenta'], 22);
    expect(producto['stockActual'], 20);
    expect(producto['stockMinimo'], 0);
    expect(producto['stockReservado'], 0);
  });
}
