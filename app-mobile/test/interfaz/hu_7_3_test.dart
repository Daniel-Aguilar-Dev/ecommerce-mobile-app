import '../soporte/escenario.dart';

void main() {
  // CP-120. Desde el detalle de venta se abre Anular venta y se solicita Motivo de anulación antes de confirmar.
  testWidgets(
    'HU-7.3 Anular venta | CP-120: Desde el detalle de venta se abre Anular venta y se solicita Motivo de anulación antes de confirmar',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      await e.montar(tester, const VentasPage());
      await pulsar(tester, 'Historial');
      await pulsar(tester, 'Venta 00031');
      await pulsar(tester, 'Anular venta');
      expect(find.text('Motivo de anulación *'), findsOneWidget);
      await pulsar(tester, 'Confirmar anulación');
      expect(
        e.solicitudes.where(
          (r) => r.method == 'PATCH' && r.url.path.endsWith('/anular'),
        ),
        isEmpty,
      );
    },
  );
}
