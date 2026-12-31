import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tolochameteo/app/theme/app_theme.dart';
import 'package:tolochameteo/core/models/favorito.dart';
import 'package:tolochameteo/core/models/prevision.dart';
import 'package:tolochameteo/core/widgets/escena_cielo.dart';
import 'package:tolochameteo/features/inicio/ui/widgets/tarjeta_municipio_inicio.dart';

void main() {
  const favorito = Favorito(
    tipo: TipoFavorito.municipio,
    id: '44051',
    nombre: 'Calanda',
    provincia: 'Teruel',
    comunidad: 'Aragón',
    latitud: 40.9522,
    longitud: -0.2328,
  );

  PrevisionMunicipio resumen({
    String descripcion = 'Muy nuboso con lluvia escasa',
  }) {
    return PrevisionMunicipio(
      id: '44051',
      nombre: 'Calanda',
      provincia: 'Teruel',
      fuente: FuentePrevision.xmlPublico,
      dias: [
        DiaPrevision(
          fecha: DateTime(2026, 11, 22),
          tempMax: 18,
          tempMin: 7,
          estadoCielo: [
            PeriodoValor(periodo: '00-24', valor: 14, descripcion: descripcion),
          ],
          probPrecipitacion: const [PeriodoValor(periodo: '00-24', valor: 60)],
          viento: const [
            PeriodoViento(periodo: '00-24', direccion: 'NE', velocidad: 15),
          ],
        ),
      ],
    );
  }

  Widget montar(Widget hijo) => MaterialApp(
    theme: AppTheme.claro,
    home: Scaffold(
      body: SingleChildScrollView(child: SizedBox(width: 320, child: hijo)),
    ),
  );

  testWidgets('muestra temperatura, escena, lluvia y viento', (tester) async {
    await tester.pumpWidget(
      montar(
        TarjetaMunicipioInicio(
          favorito: favorito,
          resumen: resumen(),
          error: null,
          cargando: false,
          alAbrir: () {},
          alQuitar: () {},
        ),
      ),
    );

    expect(find.text('Calanda'), findsOneWidget);
    expect(find.text('18°'), findsOneWidget);
    expect(find.text('7°'), findsOneWidget);
    expect(find.text('Muy nuboso con lluvia escasa'), findsOneWidget);
    expect(find.text('60 %'), findsOneWidget);
    expect(find.text('NE 15 km/h'), findsOneWidget);
    expect(find.byType(EscenaCielo), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('una descripción larga no desborda a 320 dp', (tester) async {
    await tester.pumpWidget(
      montar(
        TarjetaMunicipioInicio(
          favorito: favorito,
          resumen: resumen(
            descripcion:
                'Muy nuboso con lluvia escasa e intervalos de sol con viento '
                'fuerte y rachas muy fuertes durante toda la tarde',
          ),
          error: null,
          cargando: false,
          alAbrir: () {},
          alQuitar: () {},
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('sin viento mantiene el resto del resumen', (tester) async {
    final sinViento = PrevisionMunicipio(
      id: '44051',
      nombre: 'Calanda',
      provincia: 'Teruel',
      fuente: FuentePrevision.xmlPublico,
      dias: [
        DiaPrevision(
          fecha: DateTime(2026, 11, 22),
          tempMax: 18,
          tempMin: 7,
          estadoCielo: const [
            PeriodoValor(periodo: '00-24', valor: 14, descripcion: 'Nuboso'),
          ],
        ),
      ],
    );

    await tester.pumpWidget(
      montar(
        TarjetaMunicipioInicio(
          favorito: favorito,
          resumen: sinViento,
          error: null,
          cargando: false,
          alAbrir: () {},
          alQuitar: () {},
        ),
      ),
    );

    expect(find.text('18°'), findsOneWidget);
    expect(find.text('Nuboso'), findsOneWidget);
    expect(find.byType(EscenaCielo), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('muestra error y carga sin ocultar la tarjeta', (tester) async {
    await tester.pumpWidget(
      montar(
        TarjetaMunicipioInicio(
          favorito: favorito,
          resumen: null,
          error: 'No hay conexión',
          cargando: false,
          alAbrir: () {},
          alQuitar: () {},
        ),
      ),
    );
    expect(find.text('No hay conexión'), findsOneWidget);

    await tester.pumpWidget(
      montar(
        TarjetaMunicipioInicio(
          favorito: favorito,
          resumen: null,
          error: null,
          cargando: true,
          alAbrir: () {},
          alQuitar: () {},
        ),
      ),
    );
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
  });

  testWidgets('abre el detalle y quita el favorito', (tester) async {
    var abierto = false;
    var quitado = false;

    await tester.pumpWidget(
      montar(
        TarjetaMunicipioInicio(
          favorito: favorito,
          resumen: resumen(),
          error: null,
          cargando: false,
          alAbrir: () => abierto = true,
          alQuitar: () => quitado = true,
        ),
      ),
    );

    await tester.tap(find.text('Calanda'));
    expect(abierto, isTrue);

    await tester.tap(find.byIcon(Icons.star));
    expect(quitado, isTrue);
    expect(find.byTooltip('Mostrar en Ahora'), findsNothing);
    expect(find.byTooltip('Se muestra en Ahora'), findsNothing);
  });

  testWidgets('con dos o más municipios muestra la chincheta y sus estados', (
    tester,
  ) async {
    var elegido = 0;
    await tester.pumpWidget(
      montar(
        TarjetaMunicipioInicio(
          favorito: favorito,
          resumen: resumen(),
          error: null,
          cargando: false,
          alAbrir: () {},
          alQuitar: () {},
          esPrincipal: true,
          mostrarChincheta: true,
          alElegirPrincipal: () => elegido++,
        ),
      ),
    );
    expect(find.byIcon(Icons.push_pin), findsOneWidget);
    expect(find.byTooltip('Se muestra en Ahora'), findsOneWidget);
    expect(find.byIcon(Icons.push_pin_outlined), findsNothing);

    await tester.pumpWidget(
      montar(
        TarjetaMunicipioInicio(
          favorito: favorito,
          resumen: resumen(),
          error: null,
          cargando: false,
          alAbrir: () {},
          alQuitar: () {},
          esPrincipal: false,
          mostrarChincheta: true,
          alElegirPrincipal: () => elegido++,
        ),
      ),
    );
    expect(find.byIcon(Icons.push_pin_outlined), findsOneWidget);
    expect(find.byTooltip('Mostrar en Ahora'), findsOneWidget);
    expect(find.byIcon(Icons.push_pin), findsNothing);

    await tester.tap(find.byIcon(Icons.push_pin_outlined));
    expect(elegido, 1);
  });

  testWidgets('con dos chinchetas y nombre largo no desborda a 320 dp', (
    tester,
  ) async {
    const largoTeruel = Favorito(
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
        TarjetaMunicipioInicio(
          favorito: largoTeruel,
          resumen: resumen(),
          error: null,
          cargando: false,
          alAbrir: () {},
          alQuitar: () {},
          esPrincipal: false,
          mostrarChincheta: true,
          alElegirPrincipal: () {},
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
