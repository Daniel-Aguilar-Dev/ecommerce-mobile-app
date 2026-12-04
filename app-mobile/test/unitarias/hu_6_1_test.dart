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
  });
}
