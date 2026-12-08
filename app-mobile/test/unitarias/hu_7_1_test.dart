import '../soporte/escenario.dart';

void main() {
  // CP-113. El DTO de venta conserva líneas, cantidad, precio, subtotal, total y método de pago sin modificar sus importes.
  test('HU-7.1 Registrar venta presencial | CP-113: El DTO de venta conserva líneas, cantidad, precio, subtotal, total y método de pago sin modificar sus importes', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    final venta = VentaResponseDto.fromJson(ventaJson(saldo: 0, credito: false))
        .venta;
    expect(venta.detalles.single.cantidad, 2);
    expect(venta.detalles.single.precioUnitario, 22);
    expect(venta.detalles.single.subtotal, 44);
    expect(venta.total, 44);
    expect(venta.pagado, 44);
    expect(venta.pagos.single.metodo, MetodoPago.M_EFECTIVO);
  });
}
