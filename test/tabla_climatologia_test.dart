import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tolochameteo/core/models/observacion.dart';
import 'package:tolochameteo/core/utilidades/formato.dart';
import 'package:tolochameteo/features/estaciones/ui/widgets/tabla_climatologia.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es_ES');
  });

  ObservacionDiaria dia(
    DateTime fecha, {
    double media = 15,
    double minima = 9,
    double maxima = 21,
    double precipitacion = 0.4,
    double viento = 2.5,
    double racha = 12,
  }) {
    return ObservacionDiaria(
      fecha: fecha,
      indicativo: '9569A',
      nombre: 'CALANDA',
      provincia: 'TERUEL',
      temperaturaMedia: media,
      temperaturaMin: minima,
      temperaturaMax: maxima,
      precipitacion: precipitacion,
      vientoMedio: viento,
      rachaMax: racha,
    );
  }

  Widget montar(Widget widget) => MaterialApp(
    theme: ThemeData(useMaterial3: true),
    home: Scaffold(body: SingleChildScrollView(child: widget)),
  );

  testWidgets('muestra el periodo y el aviso cuando hay retraso', (
    tester,
  ) async {
    final dias = [for (var i = 12; i <= 18; i++) dia(DateTime(2026, 11, i))];

    await tester.pumpWidget(
      montar(TablaClimatologia(dias: dias, hoy: DateTime(2026, 11, 22))),
    );

    final periodo = tester.widget<Text>(
      find.byKey(const ValueKey('tabla-climatologia-periodo')),
    );
    expect(periodo.data, 'Del jueves 12 al miércoles 18 de noviembre');
    expect(find.text('Climatología validada'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('tabla-climatologia-aviso')),
      findsOneWidget,
    );
    final aviso = tester.widget<Text>(
      find.byKey(const ValueKey('tabla-climatologia-aviso')),
    );
    expect(aviso.data, contains('4 días de retraso'));
    expect(aviso.data, contains('18 de noviembre'));

    final tabla = tester.widget<DataTable>(find.byType(DataTable));
    expect(
      (tabla.rows.first.cells.first.child as Text).data,
      formatearFechaCorta(DateTime(2026, 11, 18)),
    );
    expect(
      (tabla.rows.last.cells.first.child as Text).data,
      formatearFechaCorta(DateTime(2026, 11, 12)),
    );

    final tema = Theme.of(tester.element(find.byType(TablaClimatologia)));
    final contenedor = tester.widget<Container>(
      find.byKey(const ValueKey('tabla-climatologia-aviso-contenedor')),
    );
    final decoracion = contenedor.decoration! as BoxDecoration;
    expect(decoracion.color, tema.colorScheme.surfaceContainerHigh);
  });

  testWidgets('no muestra el aviso si el último día es ayer', (tester) async {
    final dias = [for (var i = 15; i <= 21; i++) dia(DateTime(2026, 11, i))];

    await tester.pumpWidget(
      montar(TablaClimatologia(dias: dias, hoy: DateTime(2026, 11, 22))),
    );

    final periodo = tester.widget<Text>(
      find.byKey(const ValueKey('tabla-climatologia-periodo')),
    );
    expect(periodo.data, 'Del domingo 15 al sábado 21 de noviembre');
    expect(
      find.byKey(const ValueKey('tabla-climatologia-aviso')),
      findsNothing,
    );
  });

  testWidgets('sin climatología no renderiza la tabla', (tester) async {
    await tester.pumpWidget(montar(const TablaClimatologia(dias: [])));

    expect(find.byType(Card), findsNothing);
    expect(find.text('Climatología validada'), findsNothing);
  });
}
