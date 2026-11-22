import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tolochameteo/app/theme/app_theme.dart';
import 'package:tolochameteo/core/models/prevision.dart';
import 'package:tolochameteo/features/prevision/ui/widgets/tabla_horas.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es_ES');
  });

  testWidgets('agrupa por día con bandas y sin columna Día', (tester) async {
    final inicio = DateTime(2026, 11, 22, 12);
    final horas = [
      for (var i = 0; i < 26; i++)
        HoraPrevision(fechaHora: inicio.add(Duration(hours: i))),
    ];

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.claro,
        home: Scaffold(
          body: SingleChildScrollView(
            child: TablaHoras(horas: horas, referencia: inicio),
          ),
        ),
      ),
    );

    final cabecera = tester.widget<Text>(
      find.byKey(const ValueKey('tabla-horas-dias')),
    );
    expect(
      cabecera.data,
      'Hoy, domingo 22 de noviembre · Mañana, lunes 23 de noviembre',
    );

    expect(find.byType(DataTable), findsNothing);
    expect(find.text('Día'), findsNothing);
    expect(find.byKey(const ValueKey('banda-dia-2026-11-22')), findsOneWidget);
    expect(find.byKey(const ValueKey('banda-dia-2026-11-23')), findsOneWidget);
    expect(find.text('Hoy, domingo 22 de noviembre'), findsOneWidget);
    expect(find.text('Mañana, lunes 23 de noviembre'), findsOneWidget);

    final primera = horas.first.fechaHora.toIso8601String();
    final ultima = horas.last.fechaHora.toIso8601String();
    expect(find.byKey(ValueKey('fila-hora-$primera')), findsOneWidget);
    expect(find.byKey(ValueKey('fila-hora-$ultima')), findsOneWidget);

    final banda = tester.getTopLeft(
      find.byKey(const ValueKey('banda-dia-2026-11-23')),
    );
    final medianoche = tester.getTopLeft(
      find.byKey(
        ValueKey('fila-hora-${DateTime(2026, 11, 23).toIso8601String()}'),
      ),
    );
    expect(medianoche.dy, greaterThan(banda.dy));
    expect(
      tester.getSize(find.byKey(const ValueKey('banda-dia-2026-11-23'))).width,
      greaterThan(600),
    );
  });
}
