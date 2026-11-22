import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tolochameteo/app/shell/menu_lateral.dart';
import 'package:tolochameteo/app/shell/seccion_app.dart';

void main() {
  testWidgets('muestra el badge de avisos y navega a la sección', (
    tester,
  ) async {
    SeccionApp? seleccionada;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MenuLateral(
            seccion: SeccionApp.inicio,
            avisosCount: 3,
            onSeleccionar: (seccion) => seleccionada = seccion,
          ),
        ),
      ),
    );

    expect(find.text('Avisos'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.byType(Badge), findsOneWidget);

    await tester.tap(find.text('Avisos'));
    expect(seleccionada, SeccionApp.avisos);
  });

  testWidgets('no muestra badge si no hay avisos', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MenuLateral(
            seccion: SeccionApp.inicio,
            avisosCount: 0,
            onSeleccionar: (_) {},
          ),
        ),
      ),
    );

    expect(find.byType(Badge), findsNothing);
  });
}
