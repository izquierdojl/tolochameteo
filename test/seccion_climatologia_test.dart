import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tolochameteo/core/models/observacion.dart';
import 'package:tolochameteo/core/models/resumen_diario.dart';
import 'package:tolochameteo/features/estaciones/ui/widgets/seccion_climatologia.dart';
import 'package:tolochameteo/features/estaciones/ui/widgets/tabla_climatologia.dart';
import 'package:tolochameteo/features/estaciones/ui/widgets/tabla_resumen_reciente.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es_ES');
  });

  ObservacionDiaria validado(DateTime fecha) => ObservacionDiaria(
    fecha: fecha,
    indicativo: '9569A',
    nombre: 'CALANDA',
    provincia: 'TERUEL',
  );

  ResumenDiarioDia reciente(DateTime fecha) => ResumenDiarioDia(fecha: fecha);

  Widget montar(Widget widget) => MaterialApp(
    theme: ThemeData(useMaterial3: true),
    home: Scaffold(body: SingleChildScrollView(child: widget)),
  );

  testWidgets(
    'el bloque provisional aparece antes de la climatología validada',
    (tester) async {
      await tester.pumpWidget(
        montar(
          SeccionClimatologia(
            diasValidados: [
              for (var i = 12; i <= 18; i++) validado(DateTime(2026, 11, i)),
            ],
            diasRecientes: [
              reciente(DateTime(2026, 11, 19)),
              reciente(DateTime(2026, 11, 20)),
            ],
            elaboradoReciente: DateTime(2026, 11, 22, 0, 9),
            hoy: DateTime(2026, 11, 22),
          ),
        ),
      );

      expect(find.byType(TablaResumenReciente), findsOneWidget);
      expect(find.byType(TablaClimatologia), findsOneWidget);
      final posicionReciente = tester.getTopLeft(
        find.byType(TablaResumenReciente),
      );
      final posicionValidada = tester.getTopLeft(
        find.byType(TablaClimatologia),
      );
      expect(posicionReciente.dy, lessThan(posicionValidada.dy));
      expect(find.text('Días recientes'), findsOneWidget);
      expect(find.text('Climatología validada'), findsOneWidget);
    },
  );

  testWidgets('sin días recientes solo queda la climatología validada', (
    tester,
  ) async {
    await tester.pumpWidget(
      montar(
        SeccionClimatologia(
          diasValidados: [
            for (var i = 12; i <= 18; i++) validado(DateTime(2026, 11, i)),
          ],
          diasRecientes: const [],
          hoy: DateTime(2026, 11, 22),
        ),
      ),
    );

    expect(find.byType(TablaResumenReciente), findsNothing);
    expect(find.byType(TablaClimatologia), findsOneWidget);
  });

  testWidgets('sin climatología validada solo queda el bloque provisional', (
    tester,
  ) async {
    await tester.pumpWidget(
      montar(
        SeccionClimatologia(
          diasValidados: const [],
          diasRecientes: [reciente(DateTime(2026, 11, 20))],
          hoy: DateTime(2026, 11, 22),
        ),
      ),
    );

    expect(find.byType(TablaResumenReciente), findsOneWidget);
    expect(find.byType(TablaClimatologia), findsNothing);
  });
}
