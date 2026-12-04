import '../soporte/escenario.dart';

void main() {
  // CP-093. La bandeja del personal muestra cliente Carlos López y folio 00021 para identificar el pedido.
  testWidgets(
    'HU-6.4 Consultar pedidos entrantes | CP-093: La bandeja del personal muestra cliente Carlos López y folio 00021 para identificar el pedido',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      await e.montar(tester, const PedidosPage(), rol: 'EMPLEADO');
      expect(find.text('Cliente: Carlos López'), findsOneWidget);
      expect(find.textContaining('00021'), findsWidgets);
    },
  );
}
