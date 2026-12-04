import '../soporte/escenario.dart';

void main() {
  // CP-063. Con disponibilidad de una unidad, el formulario de venta impide agregar una segunda y muestra No hay más unidades disponibles.
  testWidgets(
    'HU-4.2 Generar salida automática por venta presencial | CP-063: Con disponibilidad de una unidad, el formulario de venta impide agregar una segunda y muestra No hay más unidades disponibles',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      e.ok('GET', '/api/v1/productos', [productoJson(stock: 10, reservado: 9)]);
      await e.montar(tester, const VentasPage(), rol: 'EMPLEADO');
      await tester.tap(find.byTooltip('Agregar al carrito').first);
      await asentar(tester);
      await tester.tap(find.byTooltip('Agregar al carrito').first);
      await asentar(tester);
      expect(find.text('No hay más unidades disponibles'), findsWidgets);
    },
  );
}
