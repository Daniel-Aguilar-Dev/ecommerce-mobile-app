import '../soporte/escenario.dart';

void main() {
  // CP-084. El listado del pedido generado muestra su folio 00021, artículos, cantidad, estado Pendiente y total 44.00.
  testWidgets(
    'HU-6.1 Generar pedido | CP-084: El listado del pedido generado muestra su folio 00021, artículos, cantidad, estado Pendiente y total 44.00',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      await e.montar(tester, const PedidosPage(), rol: 'CLIENTE');
      expect(find.textContaining('00021'), findsWidgets);
      expect(find.text('Pendiente'), findsWidgets);
      expect(find.textContaining('Coca-Cola 600 ml'), findsWidgets);
      expect(find.textContaining('44.00'), findsWidgets);
    },
  );
}
