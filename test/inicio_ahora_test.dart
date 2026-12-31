import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:tolochameteo/app/theme/app_theme.dart';
import 'package:tolochameteo/core/api/aemet_cliente.dart';
import 'package:tolochameteo/core/api/aemet_error.dart';
import 'package:tolochameteo/core/models/favorito.dart';
import 'package:tolochameteo/core/models/prevision.dart';
import 'package:tolochameteo/features/avisos/data/avisos_repositorio.dart';
import 'package:tolochameteo/features/avisos/data/configuracion_avisos_repositorio.dart';
import 'package:tolochameteo/features/avisos/ui/avisos_controller.dart';
import 'package:tolochameteo/features/configuracion/ui/configuracion_controller.dart';
import 'package:tolochameteo/features/favoritos/ui/favoritos_controller.dart';
import 'package:tolochameteo/features/inicio/ui/inicio_controller.dart';
import 'package:tolochameteo/features/inicio/ui/inicio_pantalla.dart';
import 'package:tolochameteo/features/inicio/ui/widgets/resumen_avisos_inicio.dart';
import 'package:tolochameteo/features/inicio/ui/widgets/seccion_ahora.dart';
import 'package:tolochameteo/features/inicio/ui/widgets/tarjeta_municipio_inicio.dart';

import 'avisos_test_helpers.dart';
import 'inicio_test_helpers.dart';

final _ahoraMadrid = DateTime.utc(2026, 12, 30, 13, 20);

HoraPrevision _horaMadrid() => HoraPrevision(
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

Future<AvisosController> _crearAvisos(
  FavoritosController favoritos, {
  ResultadoAvisos? resultado,
}) async {
  final avisos = AvisosController(
    repositorio: RepositorioAvisosFake(
      resultado:
          resultado ?? resultadoDemo(avisos: const [], totalAvisosEspana: 0),
    ),
    favoritos: favoritos,
    configuracion: ConfiguracionAvisosRepositorio(),
  );
  await avisos.cargarRadio();
  await avisos.cargar();
  return avisos;
}

Widget _montarInicio({
  required ConfiguracionController configuracion,
  required FavoritosController favoritos,
  required InicioController inicio,
  required AvisosController avisos,
  void Function(Favorito)? alVerMunicipio,
}) => MultiProvider(
  providers: [
    ChangeNotifierProvider.value(value: configuracion),
    ChangeNotifierProvider.value(value: favoritos),
    ChangeNotifierProvider.value(value: inicio),
    ChangeNotifierProvider.value(value: avisos),
  ],
  child: MaterialApp(
    theme: AppTheme.claro,
    home: Scaffold(
      body: InicioPantalla(
        alVerMunicipio: alVerMunicipio ?? (_) {},
        alVerEstacion: (_) {},
        alExplorar: (_) {},
        alAjustes: () {},
        alAvisos: () {},
      ),
    ),
  ),
);

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es_ES');
  });

  testWidgets('Ahora queda entre los avisos y las tarjetas', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(420, 1400);
    addTearDown(tester.view.reset);
    final favoritos = await crearFavoritosInicio(
      municipios: [municipioMadrid, municipioSantaCruz],
    );
    final configuracion = await crearConfiguracionInicio(AemetCliente());
    final repositorio = RepositorioPrevisionInicioFalso()
      ..horarias[municipioMadrid.id] = () async => previsionHorariaInicio(
        id: municipioMadrid.id,
        nombre: municipioMadrid.nombre,
        provincia: municipioMadrid.provincia,
        horas: [_horaMadrid()],
      );
    final inicio = crearInicioCon(
      favoritos: favoritos,
      repositorio: repositorio,
      configuracion: configuracion,
      reloj: () => _ahoraMadrid,
    );
    final avisos = await _crearAvisos(favoritos, resultado: resultadoDemo());

    await tester.pumpWidget(
      _montarInicio(
        configuracion: configuracion,
        favoritos: favoritos,
        inicio: inicio,
        avisos: avisos,
      ),
    );
    await tester.pumpAndSettle();

    final avisosY = tester.getTopLeft(find.byType(ResumenAvisosInicio)).dy;
    final ahoraY = tester.getTopLeft(find.byType(SeccionAhora)).dy;
    final tarjetasY = tester
        .getTopLeft(find.byType(TarjetaMunicipioInicio).first)
        .dy;
    expect(ahoraY, greaterThan(avisosY));
    expect(tarjetasY, greaterThan(ahoraY));
    expect(find.text('Previsión de las 14:00'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(SeccionAhora),
        matching: find.text('18°'),
      ),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.push_pin), findsOneWidget);
    expect(find.byIcon(Icons.push_pin_outlined), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('solo con estaciones no aparece la sección Ahora', (
    tester,
  ) async {
    final favoritos = await crearFavoritosInicio(conEstacion: true);
    final configuracion = await crearConfiguracionInicio(AemetCliente());
    final repositorio = RepositorioPrevisionInicioFalso();
    final inicio = crearInicioCon(
      favoritos: favoritos,
      repositorio: repositorio,
      configuracion: configuracion,
      reloj: () => _ahoraMadrid,
    );
    final avisos = await _crearAvisos(favoritos);

    await tester.pumpWidget(
      _montarInicio(
        configuracion: configuracion,
        favoritos: favoritos,
        inicio: inicio,
        avisos: avisos,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SeccionAhora), findsNothing);
    expect(repositorio.llamadasHorarias, isEmpty);
    expect(find.text('CALANDA'), findsOneWidget);
  });

  testWidgets('un error en Ahora no afecta a las tarjetas', (tester) async {
    final favoritos = await crearFavoritosInicio(municipios: [municipioMadrid]);
    final configuracion = await crearConfiguracionInicio(AemetCliente());
    final repositorio = RepositorioPrevisionInicioFalso()
      ..horarias[municipioMadrid.id] = () async =>
          throw const AemetError(TipoErrorAemet.red);
    final inicio = crearInicioCon(
      favoritos: favoritos,
      repositorio: repositorio,
      configuracion: configuracion,
      reloj: () => _ahoraMadrid,
    );
    final avisos = await _crearAvisos(favoritos);

    await tester.pumpWidget(
      _montarInicio(
        configuracion: configuracion,
        favoritos: favoritos,
        inicio: inicio,
        avisos: avisos,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SeccionAhora), findsOneWidget);
    expect(find.textContaining('No hay conexión'), findsOneWidget);
    expect(find.byType(TarjetaMunicipioInicio), findsOneWidget);
    expect(find.text('18°'), findsOneWidget);
    expect(find.text('7°'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('pulsar Ahora abre la previsión del municipio principal', (
    tester,
  ) async {
    final favoritos = await crearFavoritosInicio(municipios: [municipioMadrid]);
    final configuracion = await crearConfiguracionInicio(AemetCliente());
    final repositorio = RepositorioPrevisionInicioFalso()
      ..horarias[municipioMadrid.id] = () async => previsionHorariaInicio(
        id: municipioMadrid.id,
        nombre: municipioMadrid.nombre,
        provincia: municipioMadrid.provincia,
        horas: [_horaMadrid()],
      );
    final inicio = crearInicioCon(
      favoritos: favoritos,
      repositorio: repositorio,
      configuracion: configuracion,
      reloj: () => _ahoraMadrid,
    );
    final avisos = await _crearAvisos(favoritos);
    Favorito? abierto;

    await tester.pumpWidget(
      _montarInicio(
        configuracion: configuracion,
        favoritos: favoritos,
        inicio: inicio,
        avisos: avisos,
        alVerMunicipio: (favorito) => abierto = favorito,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ahora'));
    expect(abierto?.id, municipioMadrid.id);
  });
}
