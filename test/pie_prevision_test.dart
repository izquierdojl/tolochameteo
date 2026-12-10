import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tolochameteo/app/theme/app_theme.dart';
import 'package:tolochameteo/core/models/prevision.dart';
import 'package:tolochameteo/features/prevision/ui/widgets/pie_prevision.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es_ES');
  });

  Widget montar(Widget hijo) => MaterialApp(
    theme: AppTheme.claro,
    home: Scaffold(
      body: SingleChildScrollView(child: SizedBox(width: 320, child: hijo)),
    ),
  );

  testWidgets('muestra la fuente y la actualización', (tester) async {
    await tester.pumpWidget(
      montar(
        PiePrevision(
          fuente: FuentePrevision.opendata,
          elaborado: DateTime.now(),
        ),
      ),
    );

    expect(find.textContaining('AEMET OpenData'), findsOneWidget);
    expect(find.textContaining('Actualizado'), findsOneWidget);
  });

  testWidgets('muestra solo la fuente si no hay actualización', (tester) async {
    await tester.pumpWidget(
      montar(const PiePrevision(fuente: FuentePrevision.xmlPublico)),
    );

    expect(find.textContaining('AEMET XML público'), findsOneWidget);
    expect(find.textContaining('Actualizado'), findsNothing);
  });

  testWidgets('no pinta nada sin datos', (tester) async {
    await tester.pumpWidget(montar(const PiePrevision()));

    expect(find.byType(Text), findsNothing);
  });
}
