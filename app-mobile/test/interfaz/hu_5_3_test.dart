import '../soporte/escenario.dart';

void main() {
  // CP-075. CantidadInput cambia de 1 a 2 al aumentar y permite disminuir nuevamente a 1.
  testWidgets(
    'HU-5.3 Ajustar cantidad de unidades de un producto | CP-075: CantidadInput cambia de 1 a 2 al aumentar y permite disminuir nuevamente a 1',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      var cantidad = 1;
      await e.montar(
        tester,
        CantidadInput(
          min: 1,
          max: 5,
          defaultValue: 1,
          onChange: (v) => cantidad = v,
        ),
        rol: 'CLIENTE',
      );
      await tester.tap(find.byIcon(LucideIcons.plus));
      await tester.pump();
      expect(cantidad, 2);
      expect(find.text('2'), findsOneWidget);
      await tester.tap(find.byIcon(LucideIcons.minus));
      await tester.pump();
      expect(cantidad, 1);
    },
  );
}
