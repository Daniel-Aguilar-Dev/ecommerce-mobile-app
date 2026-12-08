import '../soporte/escenario.dart';

void main() {
  // CP-111. La revisión del QR requiere Continuar, seleccionar Efectivo y Confirmar entrega. La petición de entrega solo ocurre tras la confirmación explícita.
  testWidgets(
    'HU-6.10 Confirmar entrega mediante código QR | CP-111: La revisión del QR requiere Continuar, seleccionar Efectivo y Confirmar entrega',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      e.ok(
        'GET',
        '/api/v1/pedidos/qr/qr-21',
        pedidoJson(estado: 'PED_LISTO', qr: 'qr-21'),
      );
      e.ok(
        'PATCH',
        '/api/v1/pedidos/entregar/qr/qr-21',
        pedidoJson(estado: 'PED_ENTREGADO', qr: 'qr-21'),
      );
      await e.montar(tester, const PedidosPage(), rol: 'EMPLEADO');
      await resultadoEscaneo(tester, 'qr-21');
      expect(
        e.solicitudes.where((r) => r.url.path.contains('/entregar/')),
        isEmpty,
      );
      await pulsar(tester, 'Continuar');
      await pulsar(tester, 'Efectivo');
      expect(find.text('Confirmar entrega'), findsWidgets);
      expect(
        e.solicitudes.where((r) => r.url.path.contains('/entregar/')),
        isEmpty,
      );
      await pulsar(tester, 'Confirmar entrega');
      expect(
        e.solicitudes.where((r) => r.url.path.contains('/entregar/')),
        hasLength(1),
      );
    },
  );
}
