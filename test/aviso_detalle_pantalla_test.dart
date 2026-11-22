import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tolochameteo/app/theme/app_theme.dart';
import 'package:tolochameteo/core/models/aviso.dart';
import 'package:tolochameteo/features/avisos/ui/aviso_detalle_pantalla.dart';

import 'avisos_test_helpers.dart';

Widget montar(AvisoAfectado aviso, {ThemeData? tema}) => MaterialApp(
  theme: tema ?? AppTheme.claro,
  home: AvisoDetallePantalla(aviso: aviso),
);

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es_ES');
  });

  testWidgets('muestra descripción, instrucción, favoritos y enlace', (
    tester,
  ) async {
    await tester.pumpWidget(montar(avisoAfectadoDemo()));

    expect(find.text('Costeros'), findsOneWidget);
    expect(find.text('Litoral cántabro'), findsOneWidget);
    expect(find.text('Naranja'), findsOneWidget);
    expect(find.text('Descripción'), findsOneWidget);
    expect(find.text('Viento del oeste y olas de 3 m.'), findsOneWidget);
    expect(find.text('Qué hacer'), findsOneWidget);
    expect(find.text('Esté preparado y siga la predicción.'), findsOneWidget);
    expect(find.textContaining('Santander (municipio)'), findsOneWidget);
    expect(find.textContaining('Santander aeropuerto'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Ver en AEMET'), 300);
    expect(find.text('Ver en AEMET'), findsOneWidget);
    await tester.scrollUntilVisible(find.textContaining('© AEMET'), 300);
    expect(find.textContaining('© AEMET'), findsOneWidget);
  });

  testWidgets('omite la probabilidad cuando AEMET no la publica', (
    tester,
  ) async {
    final aviso = AvisoAfectado(
      aviso: avisoDemo(conProbabilidad: ''),
      favoritos: avisoAfectadoDemo().favoritos,
    );

    await tester.pumpWidget(montar(aviso));

    expect(find.textContaining('Probabilidad'), findsNothing);
    expect(find.text('Descripción'), findsOneWidget);
  });

  testWidgets('se mantiene legible en tema oscuro', (tester) async {
    await tester.pumpWidget(montar(avisoAfectadoDemo(), tema: AppTheme.oscuro));

    expect(find.text('Naranja'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
