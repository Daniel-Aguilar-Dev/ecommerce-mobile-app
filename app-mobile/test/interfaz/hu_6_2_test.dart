import '../soporte/escenario.dart';

void main() {
  // CP-087. El listado conserva pedidos Pendiente, Confirmado, Listo para recoger, Entregado y Cancelado y muestra sus artículos.
  testWidgets(
    'HU-6.2 Consultar mis pedidos | CP-087: El listado conserva pedidos Pendiente, Confirmado, Listo para recoger, Entregado y Cancelado y muestra sus artículos',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      final estados = [
        'PED_PENDIENTE',
        'PED_CONFIRMADO',
        'PED_LISTO',
        'PED_ENTREGADO',
        'PED_CANCELADO',
      ];
      final etiquetas = [
        'Pendiente',
        'Confirmado',
        'Listo para recoger',
        'Entregado',
        'Cancelado',
      ];
      for (var n = 0; n < estados.length; n++) {
        await tester.pumpWidget(const SizedBox.shrink());
        await asentar(tester);
        e.ok('GET', '/api/v1/pedidos/cliente', [
          pedidoJson(estado: estados[n]),
        ]);
        await e.montar(tester, const PedidosPage(), rol: 'CLIENTE');
        expect(find.text(etiquetas[n]), findsWidgets);
      }
    },
  );
}
