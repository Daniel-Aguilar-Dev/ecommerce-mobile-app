import '../soporte/escenario.dart';

void main() {
  // CP-119. El rechazo de anulación sin motivo devuelve null. Una anulación aceptada conserva la venta con estado Anulada y su motivo.
  test('HU-7.3 Anular venta | CP-119: El rechazo de anulación sin motivo devuelve null', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    e.error('PATCH', '/api/v1/ventas/31/anular', 'Motivo obligatorio');
    expect(await e.ventaVM.anular(ventaId: 31, motivo: ''), isNull);
    e.ok('PATCH', '/api/v1/ventas/31/anular', ventaJson(estado: 'ANULADA'));
    final venta = await e.ventaVM.anular(
      ventaId: 31,
      motivo: 'Error de captura',
    );
    expect(venta!.estaAnulada, isTrue);
    expect(venta.motivoAnulacion, 'Error de captura');
    expect(venta.id, 31);
  });
}
