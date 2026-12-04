import '../soporte/escenario.dart';

void main() {
  // CP-019. Los parámetros públicos envían nombre y categoría sin filtros internos. Los parámetros del personal incluyen stock bajo y vigencia.
  test('HU-2.2 Consultar productos | CP-019: Los parámetros públicos envían nombre y categoría sin filtros internos', () async {
    final e = Escenario();
    addTearDown(e.cerrar);
    final publico = const ProductoParamsPublic(
      query: 'Coca',
      categoria: 3,
    ).getUrlParams();
    final interno = const ProductoParams(
      query: 'Coca',
      categoria: 3,
      stockBajo: true,
      soloVigentes: true,
    ).getUrlParams();
    expect(publico, contains('query=Coca'));
    expect(publico, contains('categoria=3'));
    expect(publico, isNot(contains('stockBajo')));
    expect(interno, contains('stockBajo=true'));
    expect(interno, contains('solo_vigentes=true'));
  });
}
