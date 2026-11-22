import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tolochameteo/app/theme/app_theme.dart';
import 'package:tolochameteo/core/widgets/flecha_viento.dart';

void main() {
  Widget montar(Widget hijo) => MaterialApp(
    theme: AppTheme.claro,
    home: Scaffold(body: Center(child: hijo)),
  );

  testWidgets('muestra la flecha y el viento con rumbo textual', (
    tester,
  ) async {
    await tester.pumpWidget(
      montar(const FlechaViento(direccion: 'NE', velocidad: 15)),
    );

    expect(find.text('NE 15 km/h'), findsOneWidget);
    expect(find.byKey(const ValueKey('flecha-viento')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('acepta grados y normaliza el rumbo', (tester) async {
    await tester.pumpWidget(
      montar(const FlechaViento(grados: 45, velocidad: 20)),
    );

    expect(find.text('NE 20 km/h'), findsOneWidget);
    expect(find.byKey(const ValueKey('flecha-viento')), findsOneWidget);
  });

  testWidgets('la calma no pinta flecha', (tester) async {
    await tester.pumpWidget(
      montar(const FlechaViento(direccion: 'C', velocidad: 0)),
    );

    expect(find.text('Calma'), findsOneWidget);
    expect(find.byKey(const ValueKey('flecha-viento')), findsNothing);
    expect(find.byIcon(Icons.air), findsOneWidget);
  });

  testWidgets('sin velocidad muestra solo el rumbo', (tester) async {
    await tester.pumpWidget(montar(const FlechaViento(direccion: 'SO')));

    expect(find.text('SO'), findsOneWidget);
  });

  testWidgets('expone una etiqueta accesible', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      montar(const FlechaViento(direccion: 'NE', velocidad: 15)),
    );

    expect(find.bySemanticsLabel('Viento: NE 15 km/h'), findsOneWidget);
    handle.dispose();
  });
}
