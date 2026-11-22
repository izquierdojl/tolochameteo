import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tolochameteo/app/theme/app_theme.dart';
import 'package:tolochameteo/core/models/favorito.dart';
import 'package:tolochameteo/core/models/observacion.dart';
import 'package:tolochameteo/core/widgets/escena_cielo.dart';
import 'package:tolochameteo/features/inicio/ui/widgets/tarjeta_estacion_inicio.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es_ES');
  });

  const favorito = Favorito(
    tipo: TipoFavorito.estacion,
    id: '9569A',
    nombre: 'CALANDA',
    provincia: 'Teruel',
    comunidad: 'Aragón',
    latitud: 40.94667,
    longitud: -0.23778,
    altitud: 466,
  );

  final ahora = DateTime.now();
  final fecha = DateTime(ahora.year, ahora.month, ahora.day, 14, 30);

  Observacion observacion({
    double? precipitacion = 0.2,
    double? nieve = 0,
    double? vientoVelocidad = 15,
    double? vientoDireccion = 45,
  }) {
    return Observacion(
      idema: '9569A',
      ubicacion: 'CALANDA',
      fecha: fecha,
      temperatura: 12,
      sensacion: 11,
      humedad: 78,
      vientoVelocidad: vientoVelocidad,
      vientoDireccion: vientoDireccion,
      rachaMax: 32,
      precipitacion: precipitacion,
      nieve: nieve,
    );
  }

  Widget montar(Widget hijo) => MaterialApp(
    theme: AppTheme.claro,
    home: Scaffold(
      body: SingleChildScrollView(child: SizedBox(width: 320, child: hijo)),
    ),
  );

  testWidgets('muestra el último registro sin inventar el cielo', (
    tester,
  ) async {
    await tester.pumpWidget(
      montar(
        TarjetaEstacionInicio(
          favorito: favorito,
          resumen: observacion(),
          error: null,
          cargando: false,
          sinClave: false,
          alAbrir: () {},
          alQuitar: () {},
        ),
      ),
    );

    expect(find.text('CALANDA'), findsOneWidget);
    expect(find.text('12°'), findsOneWidget);
    expect(find.text('Sens. 11°'), findsOneWidget);
    expect(find.text('Hum. 78 %'), findsOneWidget);
    expect(find.text('NE 15 km/h'), findsOneWidget);
    expect(find.text('Racha 32 km/h'), findsOneWidget);
    expect(find.text('0,2 mm'), findsOneWidget);
    expect(find.text('Hoy 14:30'), findsOneWidget);
    expect(find.byType(EscenaCielo), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sin lluvia ni nieve no pinta sus indicadores', (tester) async {
    await tester.pumpWidget(
      montar(
        TarjetaEstacionInicio(
          favorito: favorito,
          resumen: observacion(precipitacion: 0, nieve: 0),
          error: null,
          cargando: false,
          sinClave: false,
          alAbrir: () {},
          alQuitar: () {},
        ),
      ),
    );

    expect(find.text('0,0 mm'), findsNothing);
    expect(find.byIcon(Icons.ac_unit), findsNothing);
  });

  testWidgets('sin viento mantiene temperatura y humedad', (tester) async {
    await tester.pumpWidget(
      montar(
        TarjetaEstacionInicio(
          favorito: favorito,
          resumen: observacion(vientoVelocidad: null, vientoDireccion: null),
          error: null,
          cargando: false,
          sinClave: false,
          alAbrir: () {},
          alQuitar: () {},
        ),
      ),
    );

    expect(find.text('12°'), findsOneWidget);
    expect(find.text('Hum. 78 %'), findsOneWidget);
    expect(find.byKey(const ValueKey('flecha-viento')), findsNothing);
  });

  testWidgets('explica la falta de clave y muestra errores', (tester) async {
    await tester.pumpWidget(
      montar(
        TarjetaEstacionInicio(
          favorito: favorito,
          resumen: null,
          error: null,
          cargando: false,
          sinClave: true,
          alAbrir: () {},
          alQuitar: () {},
        ),
      ),
    );
    expect(
      find.text('Añade una clave de AEMET para ver sus datos.'),
      findsOneWidget,
    );

    await tester.pumpWidget(
      montar(
        TarjetaEstacionInicio(
          favorito: favorito,
          resumen: null,
          error: 'No hay conexión',
          cargando: false,
          sinClave: false,
          alAbrir: () {},
          alQuitar: () {},
        ),
      ),
    );
    expect(find.text('No hay conexión'), findsOneWidget);
  });

  testWidgets('abre el detalle y quita el favorito', (tester) async {
    var abierto = false;
    var quitado = false;

    await tester.pumpWidget(
      montar(
        TarjetaEstacionInicio(
          favorito: favorito,
          resumen: observacion(),
          error: null,
          cargando: false,
          sinClave: false,
          alAbrir: () => abierto = true,
          alQuitar: () => quitado = true,
        ),
      ),
    );

    await tester.tap(find.text('CALANDA'));
    expect(abierto, isTrue);

    await tester.tap(find.byIcon(Icons.star));
    expect(quitado, isTrue);
  });
}
