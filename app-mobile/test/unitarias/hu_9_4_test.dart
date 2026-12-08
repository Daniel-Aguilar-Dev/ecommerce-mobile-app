import '../soporte/escenario.dart';

void main() {
  // CP-146. El dashboard conserva el total adeudado, el saldo por cliente y la fecha estimada recibidos de la API.
  test('HU-9.4 Clientes con adeudos (pagos pendientes) | CP-146: El dashboard conserva el total adeudado, el saldo por cliente y la fecha estimada recibidos de la API', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    await e.dashboardVM.cargar();
    final data = e.dashboardVM.data!;
    expect(data.totalAdeudos, 34);
    expect(data.adeudosPorCliente.single.monto, 34);
    expect(data.adeudosPorCliente.single.cliente, 'Carlos López');
    expect(
      data.adeudosPorCliente.single.fechaPagoEsperada,
      DateTime(2026, 1, 10),
    );
  });
}
