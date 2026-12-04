import '../soporte/escenario.dart';

void main() {
  // CP-098. El motivo se envía al rechazar. Una respuesta aceptada conserva Cancelado y una respuesta rechazada por motivo vacío devuelve null.
  test(
    'HU-6.6 Rechazar pedido | CP-098: El motivo se envía al rechazar',
    () async {
      final e = Escenario();
      addTearDown(e.cerrar);
      e.ok(
        'PATCH',
        '/api/v1/pedidos/rechazar/21',
        pedidoJson(estado: 'PED_CANCELADO'),
      );
      expect(
        (await e.pedidoVM.rechazar(21, 'Sin existencias'))!.estado,
        PedidoEstado.PED_CANCELADO,
      );
      expect(e.cuerpoUltimo()['motivo'], 'Sin existencias');
      e.error('PATCH', '/api/v1/pedidos/rechazar/21', 'Motivo obligatorio');
      expect(await e.pedidoVM.rechazar(21, ''), isNull);
    },
  );
}
