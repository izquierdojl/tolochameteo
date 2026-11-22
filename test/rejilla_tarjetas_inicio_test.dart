import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tolochameteo/features/inicio/ui/widgets/rejilla_tarjetas_inicio.dart';

void main() {
  Widget tarjeta(String clave) => SizedBox(
    key: ValueKey(clave),
    height: 40,
    child: const ColoredBox(color: Colors.transparent),
  );

  Widget montar({required double ancho}) => MaterialApp(
    home: Scaffold(
      body: SizedBox(
        width: ancho,
        child: RejillaTarjetasInicio(
          tarjetas: [tarjeta('a'), tarjeta('b'), tarjeta('c')],
        ),
      ),
    ),
  );

  testWidgets('en móvil apila las tarjetas en una columna', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(montar(ancho: 320));

    final a = tester.getTopLeft(find.byKey(const ValueKey('a')));
    final b = tester.getTopLeft(find.byKey(const ValueKey('b')));
    expect(b.dy, greaterThan(a.dy));
  });

  testWidgets('en pantalla ancha reparte en dos columnas', (tester) async {
    await tester.binding.setSurfaceSize(const Size(900, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(montar(ancho: 900));

    final a = tester.getTopLeft(find.byKey(const ValueKey('a')));
    final b = tester.getTopLeft(find.byKey(const ValueKey('b')));
    final c = tester.getTopLeft(find.byKey(const ValueKey('c')));

    expect(a.dy, b.dy);
    expect(b.dx, greaterThan(a.dx));
    expect(c.dy, greaterThan(a.dy));
    expect(c.dx, a.dx);
  });
}
