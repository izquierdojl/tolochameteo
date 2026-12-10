import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tolochameteo/app/theme/app_theme.dart';
import 'package:tolochameteo/core/models/prevision.dart';
import 'package:tolochameteo/features/prevision/ui/widgets/rango_termico_semanal.dart';
import 'package:tolochameteo/features/prevision/ui/widgets/tarjeta_dia.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es_ES');
  });

  DiaPrevision dia({String descripcion = 'Lluvia', bool conMuestras = true}) {
    return DiaPrevision(
      fecha: DateTime(2026, 11, 22),
      tempMax: 18,
      tempMin: 7,
      sensMax: 17,
      sensMin: 5,
      humedadMax: 80,
      humedadMin: 40,
      uvMax: 3,
      estadoCielo: [
        const PeriodoValor(periodo: '00-12', valor: 14, descripcion: 'Nuboso'),
        PeriodoValor(periodo: '12-24', valor: 24, descripcion: descripcion),
        const PeriodoValor(periodo: '00-06', valor: 14, descripcion: 'Nuboso'),
        const PeriodoValor(periodo: '06-12', valor: 14, descripcion: 'Nuboso'),
        PeriodoValor(periodo: '12-18', valor: 24, descripcion: descripcion),
        PeriodoValor(periodo: '18-24', valor: 24, descripcion: descripcion),
      ],
      probPrecipitacion: const [
        PeriodoValor(periodo: '00-12', valor: 40),
        PeriodoValor(periodo: '12-24', valor: 80),
      ],
      viento: const [
        PeriodoViento(periodo: '00-12', direccion: 'NE', velocidad: 10),
        PeriodoViento(periodo: '12-24', direccion: 'E', velocidad: 20),
      ],
      rachaMax: const [
        PeriodoValor(periodo: '00-12', valor: 30),
        PeriodoValor(periodo: '12-24', valor: 45),
      ],
      cotaNieve: const [
        PeriodoValor(periodo: '00-12', valor: 1500),
        PeriodoValor(periodo: '12-24', valor: 1300),
      ],
      temperaturasHora: conMuestras
          ? const [
              MuestraTemperatura(hora: 6, valor: 9),
              MuestraTemperatura(hora: 12, valor: 12),
              MuestraTemperatura(hora: 18, valor: 14),
              MuestraTemperatura(hora: 24, valor: 10),
            ]
          : const [],
    );
  }

  Widget montar(Widget hijo) => MaterialApp(
    theme: AppTheme.claro,
    home: Scaffold(
      body: SingleChildScrollView(child: SizedBox(width: 320, child: hijo)),
    ),
  );

  const rango = RangoTermico(minimo: 5, maximo: 20);

  testWidgets('muestra el resumen compacto y pliega el detalle', (
    tester,
  ) async {
    await tester.pumpWidget(
      montar(TarjetaDia(dia: dia(), indice: 0, rangoSemanal: rango)),
    );

    expect(find.text('Hoy'), findsOneWidget);
    expect(find.text('18°'), findsOneWidget);
    expect(find.text('7°'), findsOneWidget);
    expect(find.text('80 %'), findsOneWidget);
    expect(find.text('20'), findsOneWidget);
    expect(find.byType(BarraRangoTermico), findsOneWidget);
    expect(find.text('Por periodos'), findsNothing);
    expect(find.text('Temperatura cada 6 h'), findsNothing);
    expect(find.text('Lluvia'), findsNothing);
    expect(find.text('NE 10 km/h'), findsNothing);
    expect(find.text('Humedad 80 % / 40 %'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('expande el detalle con periodos, muestras y datos', (
    tester,
  ) async {
    await tester.pumpWidget(
      montar(TarjetaDia(dia: dia(), indice: 0, rangoSemanal: rango)),
    );

    await tester.tap(find.text('Hoy'));
    await tester.pumpAndSettle();

    expect(find.text('Lluvia'), findsWidgets);
    expect(find.text('Por periodos'), findsOneWidget);
    expect(find.text('00-12 h'), findsOneWidget);
    expect(find.text('12-24 h'), findsOneWidget);
    expect(find.text('Temperatura cada 6 h'), findsOneWidget);
    expect(find.text('6h'), findsOneWidget);
    expect(find.text('12h'), findsOneWidget);
    expect(find.text('18h'), findsOneWidget);
    expect(find.text('24h'), findsOneWidget);
    expect(find.text('40 %'), findsOneWidget);
    expect(find.text('80 %'), findsNWidgets(2));
    expect(find.text('NE 10 km/h'), findsOneWidget);
    expect(find.text('E 20 km/h'), findsOneWidget);
    expect(find.text('20'), findsOneWidget);
    expect(find.text('Racha 45 km/h'), findsOneWidget);
    expect(find.text('Nieve 1.500 m'), findsWidgets);
    expect(find.text('Sens. 17° / 5°'), findsOneWidget);
    expect(find.text('Humedad 80 % / 40 %'), findsOneWidget);
    expect(find.text('UV 3'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('una descripción larga no desborda la tarjeta', (tester) async {
    await tester.pumpWidget(
      montar(
        TarjetaDia(
          dia: dia(
            descripcion:
                'Muy nuboso con lluvia escasa e intervalos de sol con viento '
                'fuerte y rachas muy fuertes durante toda la tarde',
          ),
          indice: 0,
        ),
      ),
    );

    await tester.tap(find.text('Hoy'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('sin muestras no pinta la franja de temperatura', (tester) async {
    await tester.pumpWidget(
      montar(TarjetaDia(dia: dia(conMuestras: false), indice: 0)),
    );

    await tester.tap(find.text('Hoy'));
    await tester.pumpAndSettle();

    expect(find.text('Temperatura cada 6 h'), findsNothing);
    expect(find.text('6h'), findsNothing);
    expect(find.text('Por periodos'), findsOneWidget);
  });

  testWidgets('un periodo sin descripción no muestra un relleno', (
    tester,
  ) async {
    final sinDescripcion = DiaPrevision(
      fecha: DateTime(2026, 11, 22),
      tempMax: 18,
      tempMin: 7,
      estadoCielo: const [PeriodoValor(periodo: '00-12', valor: 14)],
    );

    await tester.pumpWidget(montar(TarjetaDia(dia: sinDescripcion, indice: 0)));

    await tester.tap(find.text('Hoy'));
    await tester.pumpAndSettle();

    expect(find.text('Sin descripción del cielo'), findsNothing);
    expect(find.text('00-12 h'), findsOneWidget);
  });

  testWidgets('sin ningún detalle no pinta el expansor', (tester) async {
    final sinDetalle = DiaPrevision(
      fecha: DateTime(2026, 11, 22),
      tempMax: 18,
      tempMin: 7,
    );

    await tester.pumpWidget(montar(TarjetaDia(dia: sinDetalle, indice: 2)));

    expect(find.byType(ExpansionTile), findsNothing);
    expect(find.text('Por periodos'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('oculta la barra si falta la máxima o la mínima', (tester) async {
    final sinMaxima = DiaPrevision(fecha: DateTime(2026, 11, 22), tempMin: 7);

    await tester.pumpWidget(
      montar(TarjetaDia(dia: sinMaxima, indice: 0, rangoSemanal: rango)),
    );

    expect(find.text('—'), findsOneWidget);
    expect(find.text('7°'), findsOneWidget);
    expect(find.byType(BarraRangoTermico), findsNothing);
  });

  testWidgets('resalta Hoy con el color primario', (tester) async {
    await tester.pumpWidget(
      montar(TarjetaDia(dia: dia(), indice: 0, rangoSemanal: rango)),
    );

    final texto = tester.widget<Text>(find.text('Hoy'));

    expect(texto.style?.color, AppTheme.claro.colorScheme.primary);
  });

  testWidgets('no desborda con título largo, lluvia y viento fuertes', (
    tester,
  ) async {
    final diaLargo = DiaPrevision(
      fecha: DateTime(2026, 11, 25),
      tempMax: 18,
      tempMin: 7,
      probPrecipitacion: const [PeriodoValor(periodo: '00-24', valor: 100)],
      viento: const [
        PeriodoViento(periodo: '00-24', direccion: 'NO', velocidad: 120),
      ],
    );

    await tester.pumpWidget(
      montar(TarjetaDia(dia: diaLargo, indice: 5, rangoSemanal: rango)),
    );

    expect(find.text('Miércoles'), findsOneWidget);
    expect(find.text('100 %'), findsOneWidget);
    expect(find.text('120'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
