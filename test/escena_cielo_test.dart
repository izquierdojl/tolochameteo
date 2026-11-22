import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tolochameteo/app/theme/app_theme.dart';
import 'package:tolochameteo/core/widgets/escena_cielo.dart';

void main() {
  Widget montar(Widget hijo) => MaterialApp(
    theme: AppTheme.claro,
    home: Scaffold(body: Center(child: hijo)),
  );

  testWidgets('pinta una escena para cada situación del cielo', (tester) async {
    final casos = <({String codigo, String descripcion, String clave})>[
      (codigo: '11', descripcion: 'Despejado', clave: 'despejado'),
      (codigo: '12', descripcion: 'Poco nuboso', clave: 'pocoNuboso'),
      (codigo: '14', descripcion: 'Nuboso', clave: 'nuboso'),
      (codigo: '16', descripcion: 'Cubierto', clave: 'cubierto'),
      (codigo: '24', descripcion: 'Nuboso con lluvia', clave: 'lluvia'),
      (codigo: '52', descripcion: 'Chubascos', clave: 'chubascos'),
      (codigo: '34', descripcion: 'Nuboso con nieve', clave: 'nieve'),
      (codigo: '62', descripcion: 'Tormenta', clave: 'tormenta'),
      (codigo: '18', descripcion: 'Niebla', clave: 'niebla'),
    ];

    for (final caso in casos) {
      await tester.pumpWidget(
        montar(EscenaCielo(codigo: caso.codigo, descripcion: caso.descripcion)),
      );
      expect(find.byKey(ValueKey('escena-${caso.clave}')), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('distingue la escena nocturna y respeta el tamaño', (
    tester,
  ) async {
    await tester.pumpWidget(
      montar(
        const EscenaCielo(codigo: '11n', descripcion: 'Despejado', tamano: 72),
      ),
    );

    final escena = find.byKey(const ValueKey('escena-despejado-noche'));
    expect(escena, findsOneWidget);
    expect(tester.getSize(escena), const Size(72, 72));
  });

  testWidgets('expone una etiqueta accesible con la descripción', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      montar(
        const EscenaCielo(
          codigo: '25',
          descripcion: 'Muy nuboso con lluvia escasa',
        ),
      ),
    );

    expect(
      find.bySemanticsLabel('Cielo: Muy nuboso con lluvia escasa'),
      findsOneWidget,
    );
    handle.dispose();
  });
}
