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

  group('vista compacta', () {
    final inicio = DateTime(2026, 11, 22, 8);
    final horas = [
      for (var i = 0; i < 30; i++)
        HoraPrevision(
          fechaHora: inicio.add(Duration(hours: i)),
          temperatura: 10.0 + i % 5,
          sensacion: 8,
          humedad: 70,
          precipitacion: 0.2,
          probPrecipitacion: 30,
          vientoVelocidad: 12,
          vientoDireccion: 'NE',
          racha: 28,
          nieve: i == 1 ? 1 : null,
        ),
    ];

    Future<void> montar(WidgetTester tester, double ancho) async {
      tester.view.physicalSize = Size(ancho, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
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
    }

    testWidgets('a 320 dp no hay scroll horizontal ni desbordes', (
      tester,
    ) async {
      await montar(tester, 320);
      expect(tester.takeException(), isNull);
      expect(find.byType(SingleChildScrollView), findsOneWidget);
      expect(
        find.byKey(ValueKey('fila-hora-${inicio.toIso8601String()}')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('banda-dia-2026-11-22')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('franja-2026-11-22-6')), findsOneWidget);
      expect(find.byKey(const ValueKey('tabla-horas-nota')), findsOneWidget);
    });

    testWidgets('la franja inicial está desplegada y las demás plegadas', (
      tester,
    ) async {
      await montar(tester, 320);
      final primera = inicio.toIso8601String();
      expect(find.byKey(ValueKey('hora-compacta-$primera')), findsOneWidget);
      final otra = inicio.add(const Duration(hours: 6)).toIso8601String();
      expect(find.byKey(ValueKey('hora-compacta-$otra')), findsNothing);

      await tester.tap(find.byKey(const ValueKey('franja-2026-11-22-12')));
      await tester.pumpAndSettle();
      expect(find.byKey(ValueKey('hora-compacta-$otra')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('franja-2026-11-22-6')));
      await tester.pumpAndSettle();
      expect(find.byKey(ValueKey('hora-compacta-$primera')), findsNothing);
    });

    testWidgets('al tocar una hora se despliega y pliega el detalle', (
      tester,
    ) async {
      await montar(tester, 320);
      expect(find.text('Humedad 70 %'), findsNothing);
      final primera = inicio.toIso8601String();
      await tester.tap(find.byKey(ValueKey('hora-compacta-$primera')));
      await tester.pumpAndSettle();
      expect(find.text('Humedad 70 %'), findsOneWidget);
      expect(find.text('Sensación 8°'), findsOneWidget);
      expect(find.textContaining('Nieve'), findsNothing);

      await tester.tap(find.byKey(ValueKey('hora-compacta-$primera')));
      await tester.pumpAndSettle();
      expect(find.text('Humedad 70 %'), findsNothing);
    });

    testWidgets('el detalle incluye nieve solo si hay valores', (tester) async {
      await montar(tester, 320);
      final conNieve = inicio.add(const Duration(hours: 1)).toIso8601String();
      await tester.tap(find.byKey(ValueKey('hora-compacta-$conNieve')));
      await tester.pumpAndSettle();
      expect(find.text('Nieve 1 mm'), findsOneWidget);
    });

    testWidgets('a 800 dp se mantiene la tabla completa', (tester) async {
      await montar(tester, 800);
      expect(
        find.byKey(ValueKey('fila-hora-${inicio.toIso8601String()}')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('tabla-horas-nota')), findsNothing);
    });
  });
}
