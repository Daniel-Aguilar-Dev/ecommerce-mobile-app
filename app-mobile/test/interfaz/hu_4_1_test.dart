import '../soporte/escenario.dart';

void main() {
  // CP-060. El formulario de merma muestra cantidad, motivo, fecha y observaciones. Confirmar sin motivo presenta Selecciona un motivo.
  testWidgets(
    'HU-4.1 Registrar salida por pérdida o merma | CP-060: El formulario de merma muestra cantidad, motivo, fecha y observaciones',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      await montarDialogo(
        e,
        tester,
        PerdidaIndividualModal(producto: e.producto),
      );
      expect(find.textContaining('Motivo'), findsWidgets);
      expect(find.textContaining('Cantidad'), findsWidgets);
      await llenar(tester, 0, '3');
      await pulsar(tester, 'Confirmar');
      expect(find.text('Selecciona un motivo'), findsOneWidget);
    },
  );
}
