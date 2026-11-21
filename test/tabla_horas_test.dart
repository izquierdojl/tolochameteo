import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tolochameteo/core/models/prevision.dart';
import 'package:tolochameteo/core/utilidades/formato.dart';
import 'package:tolochameteo/features/prevision/ui/widgets/tabla_horas.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es_ES');
  });

  testWidgets('la tabla horaria muestra el día y marca el cambio a las 00:00', (
    tester,
  ) async {
    final inicio = DateTime(2026, 11, 22, 12);
    final horas = [
      for (var i = 0; i < 26; i++)
        HoraPrevision(fechaHora: inicio.add(Duration(hours: i))),
    ];

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(useMaterial3: true),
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

    final dia22 = formatearFechaCorta(DateTime(2026, 11, 22));
    final dia23 = formatearFechaCorta(DateTime(2026, 11, 23));
    expect(find.text(dia22), findsOneWidget);
    expect(find.text(dia23), findsOneWidget);
    expect(find.byKey(const ValueKey('dia-2026-11-24')), findsNothing);

    final tabla = tester.widget<DataTable>(find.byType(DataTable));
    final medianoche = tabla.rows[12];
    expect((medianoche.cells.first.child as Text).data, dia23);
    expect(medianoche.cells[1].child, isA<Text>());
    expect((medianoche.cells[1].child as Text).data, '00:00');
    expect(tabla.rows[13].cells.first.child, isA<SizedBox>());

    final tema = Theme.of(tester.element(find.byType(TablaHoras)));
    expect(
      medianoche.color?.resolve(const <WidgetState>{}),
      tema.colorScheme.surfaceContainerHigh,
    );
    expect(tabla.rows[0].color?.resolve(const <WidgetState>{}), isNull);
  });
}
