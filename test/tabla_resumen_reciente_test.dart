import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tolochameteo/core/models/resumen_diario.dart';
import 'package:tolochameteo/core/utilidades/formato.dart';
import 'package:tolochameteo/features/estaciones/ui/widgets/tabla_resumen_reciente.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es_ES');
  });

  ResumenDiarioDia dia(DateTime fecha) => ResumenDiarioDia(
    fecha: fecha,
    temperaturaMedia: 15.9,
    temperaturaMin: 11.5,
    temperaturaMax: 20.4,
    precipitacion: 1.2,
    vientoMaximo: 23 / 3.6,
    rachaMax: 42 / 3.6,
  );

  Widget montar(Widget widget) => MaterialApp(
    theme: ThemeData(useMaterial3: true),
    home: Scaffold(body: SingleChildScrollView(child: widget)),
  );

  testWidgets('muestra el bloque provisional con periodo, aviso y valores', (
    tester,
  ) async {
    await tester.pumpWidget(
      montar(
        TablaResumenReciente(
          dias: [dia(DateTime(2026, 11, 19)), dia(DateTime(2026, 11, 20))],
          elaborado: DateTime(2026, 11, 22, 0, 9),
        ),
      ),
    );

    expect(find.text('Días recientes'), findsOneWidget);
    expect(find.text('Provisional'), findsOneWidget);
    final periodo = tester.widget<Text>(
      find.byKey(const ValueKey('tabla-resumen-periodo')),
    );
    expect(periodo.data, 'Del jueves 19 al viernes 20 de noviembre');
    expect(find.textContaining('Actualizado'), findsOneWidget);
    expect(find.byKey(const ValueKey('tabla-resumen-aviso')), findsOneWidget);
    expect(
      find.textContaining('control de calidad en tiempo real'),
      findsOneWidget,
    );
    expect(find.text('15,9°'), findsNWidgets(2));
    expect(find.text('11,5°'), findsNWidgets(2));
    expect(find.text('20,4°'), findsNWidgets(2));
    expect(find.text('1,2 mm'), findsNWidgets(2));
    expect(find.text('6,4 m/s'), findsNWidgets(2));
    expect(find.text('11,7 m/s'), findsNWidgets(2));

    final tabla = tester.widget<DataTable>(find.byType(DataTable));
    expect(
      (tabla.rows.first.cells.first.child as Text).data,
      formatearFechaCorta(DateTime(2026, 11, 20)),
    );
    expect(
      (tabla.rows.last.cells.first.child as Text).data,
      formatearFechaCorta(DateTime(2026, 11, 19)),
    );

    final tema = Theme.of(tester.element(find.byType(TablaResumenReciente)));
    final chip = tester.widget<Container>(
      find.byKey(const ValueKey('tabla-resumen-provisional')),
    );
    final decoracion = chip.decoration! as BoxDecoration;
    expect(decoracion.color, tema.colorScheme.secondaryContainer);
  });

  testWidgets('sin días recientes no renderiza el bloque', (tester) async {
    await tester.pumpWidget(montar(const TablaResumenReciente(dias: [])));

    expect(find.byType(Card), findsNothing);
    expect(find.text('Días recientes'), findsNothing);
  });
}
