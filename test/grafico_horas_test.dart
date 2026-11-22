import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tolochameteo/core/models/prevision.dart';
import 'package:tolochameteo/features/prevision/ui/widgets/grafico_horas.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es_ES');
  });

  testWidgets('el gráfico marca la medianoche con el día nuevo', (
    tester,
  ) async {
    final inicio = DateTime(2026, 11, 21, 12);
    final horas = [
      for (var i = 0; i < 40; i++)
        HoraPrevision(
          fechaHora: inicio.add(Duration(hours: i)),
          temperatura: 10 + (i % 8),
        ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(useMaterial3: true),
        home: Scaffold(
          body: SingleChildScrollView(child: GraficoHoras(horas: horas)),
        ),
      ),
    );

    expect(find.text('Dom 22'), findsNWidgets(2));
    expect(find.text('Lun 23'), findsNWidgets(2));
    expect(find.text('00h'), findsNWidgets(2));
  });
}
