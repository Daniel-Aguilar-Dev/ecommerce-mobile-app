import '../soporte/escenario.dart';

void main() {
  // CP-059. El ViewModel envía cantidad, motivo y observaciones. La aceptación devuelve true y los rechazos por cantidad, motivo o permisos devuelven false.
  test('HU-4.1 Registrar salida por pérdida o merma | CP-059: El ViewModel envía cantidad, motivo y observaciones', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    final vm = SalidaViewModel(repository: e.salidas);
    addTearDown(vm.dispose);
    e.ok('POST', '/api/v1/salidas', null);
    expect(
      await vm.registrar(
        productoId: 8,
        cantidad: 3,
        motivo: 'DANADO',
        observaciones: 'Empaque dañado',
      ),
      isTrue,
    );
    expect(e.cuerpoUltimo()['motivo'], 'DANADO');
    for (final cantidad in [0, -2, 11]) {
      e.error('POST', '/api/v1/salidas', 'Cantidad inválida');
      expect(
        await vm.registrar(productoId: 8, cantidad: cantidad, motivo: 'DANADO'),
        isFalse,
      );
    }
    e.error('POST', '/api/v1/salidas', 'Motivo requerido');
    expect(await vm.registrar(productoId: 8, cantidad: 3, motivo: ''), isFalse);
  });
}
