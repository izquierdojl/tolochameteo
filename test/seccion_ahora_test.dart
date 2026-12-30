import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tolochameteo/app/theme/app_theme.dart';
import 'package:tolochameteo/core/models/favorito.dart';
import 'package:tolochameteo/core/models/prevision.dart';
import 'package:tolochameteo/core/widgets/escena_cielo.dart';
import 'package:tolochameteo/core/widgets/pildora_dato.dart';
import 'package:tolochameteo/core/widgets/pildora_viento.dart';
import 'package:tolochameteo/features/inicio/ui/widgets/seccion_ahora.dart';

const favorito = Favorito(
  tipo: TipoFavorito.municipio,
  id: '44051',
  nombre: 'Calanda',
  provincia: 'Teruel',
  comunidad: 'Aragón',
  latitud: 40.9522,
  longitud: -0.2328,
);

HoraPrevision horaCompleta() => HoraPrevision(
  fechaHora: DateTime(2026, 12, 30, 14),
  codigoCielo: '14',
  descripcionCielo: 'Nuboso',
  temperatura: 18,
  sensacion: 17,
  humedad: 78,
  precipitacion: 0.2,
  probPrecipitacion: 60,
  vientoDireccion: 'NE',
  vientoVelocidad: 15,
  racha: 32,
);

Widget montar(Widget hijo, {bool oscuro = false, double ancho = 360}) =>
    MaterialApp(
      theme: oscuro ? AppTheme.oscuro : AppTheme.claro,
      home: Scaffold(
        body: SingleChildScrollView(
          child: SizedBox(width: ancho, child: hijo),
        ),
      ),
    );

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es_ES');
  });

  testWidgets('muestra todos los datos horarios disponibles', (tester) async {
    await tester.pumpWidget(
      montar(
        SeccionAhora(
          favorito: favorito,
          hora: horaCompleta(),
          cargando: false,
          error: null,
          alAbrir: () {},
        ),
      ),
    );

    expect(find.text('Ahora'), findsOneWidget);
    expect(find.text('Calanda'), findsOneWidget);
    expect(find.text('Previsión de las 14:00'), findsOneWidget);
    expect(find.text('Nuboso'), findsOneWidget);
    expect(find.text('18°'), findsOneWidget);
    expect(find.text('Sens. 17°'), findsOneWidget);
    expect(find.text('60 % · 0,2 mm'), findsOneWidget);
    expect(find.text('NE 15 km/h'), findsOneWidget);
    expect(find.text('Racha 32 km/h'), findsOneWidget);
    expect(find.text('Hum. 78 %'), findsOneWidget);
    expect(find.byType(EscenaCielo), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('omite los valores ausentes sin inventarlos', (tester) async {
    await tester.pumpWidget(
      montar(
        SeccionAhora(
          favorito: favorito,
          hora: HoraPrevision(
            fechaHora: DateTime(2026, 12, 30, 14),
            temperatura: 12,
          ),
          cargando: false,
          error: null,
          alAbrir: () {},
        ),
      ),
    );

    expect(find.text('12°'), findsOneWidget);
    expect(find.text('Previsión de las 14:00'), findsOneWidget);
    expect(find.byType(EscenaCielo), findsNothing);
    expect(find.byType(PildoraDato), findsNothing);
    expect(find.byType(PildoraViento), findsNothing);
    expect(find.textContaining('—'), findsNothing);
    expect(find.textContaining('Sens.'), findsNothing);
    expect(find.textContaining('Racha'), findsNothing);
    expect(find.textContaining('Hum.'), findsNothing);
  });

  testWidgets('en precipitación muestra probabilidad y cantidad si llueve', (
    tester,
  ) async {
    await tester.pumpWidget(
      montar(
        SeccionAhora(
          favorito: favorito,
          hora: HoraPrevision(
            fechaHora: DateTime(2026, 12, 30, 14),
            probPrecipitacion: 0,
            precipitacion: 0,
          ),
          cargando: false,
          error: null,
          alAbrir: () {},
        ),
      ),
    );
    expect(find.text('0 %'), findsOneWidget);
    expect(find.textContaining('mm'), findsNothing);
  });

  testWidgets('muestra carga con el nombre del municipio', (tester) async {
    await tester.pumpWidget(
      montar(
        SeccionAhora(
          favorito: favorito,
          hora: null,
          cargando: true,
          error: null,
          alAbrir: () {},
        ),
      ),
    );

    expect(find.text('Cargando previsión de Calanda…'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.text('No hay previsión para esta hora'), findsNothing);
  });

  testWidgets('muestra el error sin confundirlo con falta de hora', (
    tester,
  ) async {
    await tester.pumpWidget(
      montar(
        SeccionAhora(
          favorito: favorito,
          hora: null,
          cargando: false,
          error: 'No hay conexión o AEMET no responde.',
          alAbrir: () {},
        ),
      ),
    );

    expect(find.text('No hay conexión o AEMET no responde.'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(find.text('No hay previsión para esta hora'), findsNothing);
  });

  testWidgets('indica que no hay previsión para esta hora', (tester) async {
    await tester.pumpWidget(
      montar(
        SeccionAhora(
          favorito: favorito,
          hora: null,
          cargando: false,
          error: null,
          alAbrir: () {},
        ),
      ),
    );

    expect(find.text('No hay previsión para esta hora'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets('se ve en tema claro y oscuro sin errores', (tester) async {
    for (final oscuro in [false, true]) {
      await tester.pumpWidget(
        montar(
          SeccionAhora(
            favorito: favorito,
            hora: horaCompleta(),
            cargando: false,
            error: null,
            alAbrir: () {},
          ),
          oscuro: oscuro,
        ),
      );
      expect(find.text('18°'), findsOneWidget);
      expect(find.text('Previsión de las 14:00'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('a 320 dp no desborda con nombre y cielo largos', (tester) async {
    const favoritoLargo = Favorito(
      tipo: TipoFavorito.municipio,
      id: '44190',
      nombre: 'Nombre de municipio larguísimo de la provincia',
      provincia: 'Teruel',
      comunidad: 'Aragón',
      latitud: 40.75,
      longitud: -0.9,
    );
    await tester.pumpWidget(
      montar(
        SeccionAhora(
          favorito: favoritoLargo,
          hora: HoraPrevision(
            fechaHora: DateTime(2026, 12, 30, 14),
            codigoCielo: '25',
            descripcionCielo:
                'Muy nuboso con lluvia escasa e intervalos de sol con viento '
                'fuerte y rachas muy fuertes durante toda la tarde',
            temperatura: 18,
            sensacion: 17,
            humedad: 78,
            precipitacion: 12.4,
            probPrecipitacion: 100,
            vientoDireccion: 'NE',
            vientoVelocidad: 55,
            racha: 95,
          ),
          cargando: false,
          error: null,
          alAbrir: () {},
        ),
        ancho: 320,
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('abre la previsión al pulsarla', (tester) async {
    var abierto = false;
    await tester.pumpWidget(
      montar(
        SeccionAhora(
          favorito: favorito,
          hora: horaCompleta(),
          cargando: false,
          error: null,
          alAbrir: () => abierto = true,
        ),
      ),
    );

    await tester.tap(find.text('Ahora'));
    expect(abierto, isTrue);
  });
}
