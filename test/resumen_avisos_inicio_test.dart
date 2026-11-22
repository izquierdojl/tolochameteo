import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tolochameteo/app/theme/app_theme.dart';
import 'package:tolochameteo/core/models/aviso.dart';
import 'package:tolochameteo/features/inicio/ui/widgets/resumen_avisos_inicio.dart';

void main() {
  Widget montar(Widget hijo) => MaterialApp(
    theme: AppTheme.claro,
    home: Scaffold(body: hijo),
  );

  testWidgets('resume los avisos activos con su nivel y favoritos', (
    tester,
  ) async {
    var abierto = false;
    await tester.pumpWidget(
      montar(
        ResumenAvisosInicio(
          total: 2,
          nivel: NivelAviso.naranja,
          favoritos: 3,
          esProximo: false,
          alAbrir: () => abierto = true,
        ),
      ),
    );

    expect(find.text('2 avisos activos'), findsOneWidget);
    expect(find.text('Nivel naranja · 3 favoritos'), findsOneWidget);

    await tester.tap(find.text('Ver'));
    expect(abierto, isTrue);
  });

  testWidgets('distingue un aviso próximo', (tester) async {
    await tester.pumpWidget(
      montar(
        ResumenAvisosInicio(
          total: 1,
          nivel: NivelAviso.amarillo,
          favoritos: 1,
          esProximo: true,
          alAbrir: () {},
        ),
      ),
    );

    expect(find.text('Próximo aviso de AEMET'), findsOneWidget);
    expect(find.textContaining('Nivel amarillo'), findsOneWidget);
  });
}
