import '../soporte/escenario.dart';

void main() {
  // CP-041. La página de categorías muestra Bebidas cuando existe y una vista de lista vacía al recibir cero registros.
  testWidgets(
    'HU-2.9 Consultar categorias de productos | CP-041: La página de categorías muestra Bebidas cuando existe y una vista de lista vacía al recibir cero registros',
    (tester) async {
      final e = Escenario();
      addTearDown(e.cerrar);
      await e.montar(tester, const CategoriasPage());
      expect(find.text('Bebidas'), findsWidgets);
      await tester.pumpWidget(const SizedBox.shrink());
      await asentar(tester);
      e.ok('GET', '/api/v1/categorias', []);
      await e.montar(tester, const CategoriasPage());
      expect(find.byType(CategoriaCard), findsNothing);
      expect(find.byType(StatusView), findsWidgets);
    },
  );
}
