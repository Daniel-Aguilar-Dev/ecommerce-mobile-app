import '../soporte/escenario.dart';

void main() {
  // CP-056. El historial muestra filtros de fecha, cantidad, proveedor, responsable y costos para el administrador.
  testWidgets(
    'HU-3.2 Consultar historial de entradas | CP-056: El historial muestra filtros de fecha, cantidad, proveedor, responsable y costos para el administrador',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      await e.montar(tester, const HistorialEntradasProducto(productoId: 8));
      expect(find.text('Desde'), findsOneWidget);
      expect(find.text('Hasta'), findsOneWidget);
      expect(find.textContaining('Cantidad: 10'), findsOneWidget);
      expect(find.textContaining('Proveedor:'), findsOneWidget);
      expect(find.textContaining('Registró:'), findsOneWidget);
      expect(find.textContaining('Costo unitario:'), findsOneWidget);
      expect(e.solicitudes.last.url.queryParameters['productoId'], '8');
    },
  );
}
