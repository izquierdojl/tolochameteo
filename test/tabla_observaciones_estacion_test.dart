import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tolochameteo/core/models/observacion.dart';
import 'package:tolochameteo/features/estaciones/ui/widgets/tabla_observaciones_estacion.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es_ES');
  });

  testWidgets('muestra la observación más reciente en la primera fila', (
    tester,
  ) async {
    final ahora = DateTime.now();
    Observacion observacion(int hora) => Observacion(
      idema: '9569A',
      ubicacion: 'CALANDA',
      fecha: DateTime(ahora.year, ahora.month, ahora.day, hora),
      temperatura: 12,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(useMaterial3: true),
        home: Scaffold(
          body: SingleChildScrollView(
            child: TablaObservacionesEstacion(
              observaciones: [
                observacion(10),
                observacion(12),
                observacion(11),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text('Más reciente arriba'), findsOneWidget);
    final tabla = tester.widget<DataTable>(find.byType(DataTable));
    expect((tabla.rows.first.cells.first.child as Text).data, 'Hoy 12:00');
    expect((tabla.rows.last.cells.first.child as Text).data, 'Hoy 10:00');
  });
}
