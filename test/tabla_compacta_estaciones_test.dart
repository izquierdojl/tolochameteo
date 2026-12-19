import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tolochameteo/core/models/observacion.dart';
import 'package:tolochameteo/core/models/resumen_diario.dart';
import 'package:tolochameteo/features/estaciones/ui/widgets/tabla_climatologia.dart';
import 'package:tolochameteo/features/estaciones/ui/widgets/tabla_observaciones_estacion.dart';
import 'package:tolochameteo/features/estaciones/ui/widgets/tabla_resumen_reciente.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es_ES');
  });

  Future<void> montar(WidgetTester tester, Widget tabla, double ancho) async {
    tester.view.physicalSize = Size(ancho, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(useMaterial3: true),
        home: Scaffold(body: SingleChildScrollView(child: tabla)),
      ),
    );
  }

  final ahora = DateTime.now();
  final observaciones = [
    for (var h = 8; h <= 12; h++)
      Observacion(
        idema: '9569A',
        ubicacion: 'CALANDA',
        fecha: DateTime(ahora.year, ahora.month, ahora.day, h),
        temperatura: 12,
        sensacion: 10,
        humedad: 65,
        precipitacion: 0,
        vientoVelocidad: 15,
        vientoDireccion: 90,
        rachaMax: 30,
      ),
  ];

  testWidgets('observación: compacta a 320 dp y detalle desplegable', (
    tester,
  ) async {
    await montar(
      tester,
      TablaObservacionesEstacion(observaciones: observaciones),
      320,
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(DataTable), findsNothing);
    expect(find.byKey(const ValueKey('tabla-compacta')), findsOneWidget);
    expect(find.text('Hoy 12:00'), findsOneWidget);
    expect(find.textContaining('Humedad'), findsNothing);

    await tester.tap(find.text('Hoy 12:00'));
    await tester.pumpAndSettle();
    expect(find.text('Humedad 65 %'), findsOneWidget);
    expect(find.text('Sensación 10°'), findsOneWidget);

    await tester.tap(find.text('Hoy 12:00'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Humedad'), findsNothing);
  });

  testWidgets('observación: a 800 dp mantiene la tabla completa', (
    tester,
  ) async {
    await montar(
      tester,
      TablaObservacionesEstacion(observaciones: observaciones),
      800,
    );
    expect(find.byType(DataTable), findsOneWidget);
    expect(find.byKey(const ValueKey('tabla-compacta')), findsNothing);
  });

  testWidgets('observación: campos ausentes muestran guion en el detalle', (
    tester,
  ) async {
    await montar(
      tester,
      TablaObservacionesEstacion(
        observaciones: [
          Observacion(
            idema: '1',
            ubicacion: 'X',
            fecha: DateTime(ahora.year, ahora.month, ahora.day, 9),
          ),
        ],
      ),
      320,
    );
    await tester.tap(find.text('Hoy 09:00'));
    await tester.pumpAndSettle();
    expect(find.text('Humedad —'), findsOneWidget);
    expect(find.text('Sensación —'), findsOneWidget);
  });

  testWidgets('climatología compacta mantiene aviso, orden y detalle', (
    tester,
  ) async {
    final dias = [
      for (var i = 12; i <= 18; i++)
        ObservacionDiaria(
          fecha: DateTime(2026, 11, i),
          indicativo: '9569A',
          nombre: 'CALANDA',
          provincia: 'TERUEL',
          temperaturaMedia: 15,
          temperaturaMin: 9,
          temperaturaMax: 21,
          precipitacion: 0.4,
          vientoMedio: 2.5,
          rachaMax: 12,
        ),
    ];
    await montar(
      tester,
      TablaClimatologia(dias: dias, hoy: DateTime(2026, 11, 22)),
      320,
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(DataTable), findsNothing);
    expect(
      find.byKey(const ValueKey('tabla-climatologia-aviso')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('tabla-climatologia-periodo')),
      findsOneWidget,
    );
    final primera = tester.getTopLeft(
      find.byKey(ValueKey('clim-${DateTime(2026, 11, 18).toIso8601String()}')),
    );
    final ultima = tester.getTopLeft(
      find.byKey(ValueKey('clim-${DateTime(2026, 11, 12).toIso8601String()}')),
    );
    expect(primera.dy, lessThan(ultima.dy));

    await tester.tap(
      find.byKey(ValueKey('clim-${DateTime(2026, 11, 18).toIso8601String()}')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Viento medio 2.5 m/s'), findsOneWidget);
    expect(find.text('Racha 12.0 m/s'), findsOneWidget);
    expect(find.text('Media 15°'), findsOneWidget);
  });

  testWidgets('días recientes compacta mantiene la etiqueta Provisional', (
    tester,
  ) async {
    await montar(
      tester,
      TablaResumenReciente(
        dias: [
          for (var i = 19; i <= 21; i++)
            ResumenDiarioDia(
              fecha: DateTime(2026, 11, i),
              temperaturaMedia: 14,
              temperaturaMin: 8,
              temperaturaMax: 20,
              precipitacion: 1,
              vientoMaximo: 5,
              rachaMax: 9,
            ),
        ],
      ),
      320,
    );
    expect(tester.takeException(), isNull);
    expect(
      find.byKey(const ValueKey('tabla-resumen-provisional')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('tabla-resumen-aviso')), findsOneWidget);
    expect(find.byType(DataTable), findsNothing);
    await tester.tap(
      find.byKey(
        ValueKey('resumen-${DateTime(2026, 11, 21).toIso8601String()}'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Viento máx.'), findsWidgets);
  });
}
