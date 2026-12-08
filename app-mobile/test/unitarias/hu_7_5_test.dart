import '../soporte/escenario.dart';

void main() {
  // CP-125. El modelo distingue pago Pendiente, Parcial y Pagada según el saldo. El ViewModel conserva la misma venta tras un abono.
  test('HU-7.5 Registrar pago de venta pendiente | CP-125: El modelo distingue pago Pendiente, Parcial y Pagada según el saldo', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    expect(
      VentaResponseDto.fromJson(ventaJson()).venta.estadoPago,
      EstadoPagoVenta.pendiente,
    );
    expect(
      VentaResponseDto.fromJson(ventaJson(saldo: 34)).venta.estadoPago,
      EstadoPagoVenta.parcial,
    );
    expect(
      VentaResponseDto.fromJson(ventaJson(saldo: 0)).venta.estadoPago,
      EstadoPagoVenta.pagada,
    );
    e.ok('POST', '/api/v1/ventas/31/abonos', ventaJson(saldo: 34));
    expect(
      (await e.ventaVM.registrarAbono(
        ventaId: 31,
        monto: 10,
        metodoPago: MetodoPago.M_EFECTIVO,
        liquidar: false,
      ))!.id,
      31,
    );
  });
}
