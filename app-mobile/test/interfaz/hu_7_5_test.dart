import '../soporte/escenario.dart';

void main() {
  // CP-126. El detalle de venta muestra Historial de abonos y permite abrir Registrar abono a venta con monto, método y Liquidar deuda.
  testWidgets(
    'HU-7.5 Registrar pago de venta pendiente | CP-126: El detalle de venta muestra Historial de abonos y permite abrir Registrar abono a venta con monto, método y Liquidar deuda',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      await e.montar(tester, const VentasPage());
      await pulsar(tester, 'Historial');
      await pulsar(tester, 'Venta 00031');
      expect(find.text('Historial de abonos'), findsOneWidget);
      await pulsar(tester, 'Registrar abono');
      expect(find.text('Registrar abono a venta'), findsOneWidget);
      expect(find.text('Monto a abonar *'), findsOneWidget);
      expect(find.text('Liquidar deuda'), findsOneWidget);
    },
  );
}
