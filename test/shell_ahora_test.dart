import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:tolochameteo/app/shell/shell_pantalla.dart';
import 'package:tolochameteo/app/theme/app_theme.dart';
import 'package:tolochameteo/core/api/aemet_cliente.dart';
import 'package:tolochameteo/core/models/prevision.dart';
import 'package:tolochameteo/core/servicios/actualizaciones.dart';
import 'package:tolochameteo/features/actualizaciones/ui/actualizaciones_controller.dart';
import 'package:tolochameteo/features/avisos/data/configuracion_avisos_repositorio.dart';
import 'package:tolochameteo/features/avisos/data/preferencias_avisos_repositorio.dart';
import 'package:tolochameteo/features/avisos/ui/avisos_controller.dart';
import 'package:tolochameteo/features/avisos/ui/notificaciones_avisos_controller.dart';
import 'package:tolochameteo/features/configuracion/ui/configuracion_controller.dart';
import 'package:tolochameteo/features/favoritos/ui/favoritos_controller.dart';
import 'package:tolochameteo/features/inicio/ui/inicio_controller.dart';

import 'actualizaciones_test_helpers.dart';
import 'avisos_test_helpers.dart';
import 'inicio_test_helpers.dart';
import 'notificaciones_test_helpers.dart';

HoraPrevision _hora(int hora, double temperatura) => HoraPrevision(
  fechaHora: DateTime(2026, 12, 30, hora),
  codigoCielo: '14',
  descripcionCielo: 'Nuboso',
  temperatura: temperatura,
);

class _EntornoShell {
  DateTime ahora = DateTime.utc(2026, 12, 30, 13, 20);
  late final RepositorioPrevisionInicioFalso repositorio;

  Future<Widget> crearApp() async {
    final favoritos = await crearFavoritosInicio(municipios: [municipioMadrid]);
    final configuracion = await crearConfiguracionInicio(AemetCliente());
    repositorio = RepositorioPrevisionInicioFalso()
      ..horarias[municipioMadrid.id] = () async => previsionHorariaInicio(
        id: municipioMadrid.id,
        nombre: municipioMadrid.nombre,
        provincia: municipioMadrid.provincia,
        horas: [_hora(14, 18), _hora(15, 19)],
      );
    final inicio = crearInicioCon(
      favoritos: favoritos,
      repositorio: repositorio,
      configuracion: configuracion,
      reloj: () => ahora,
    );
    final avisos = AvisosController(
      repositorio: RepositorioAvisosFake(
        resultado: resultadoDemo(avisos: const [], totalAvisosEspana: 0),
      ),
      favoritos: favoritos,
      configuracion: ConfiguracionAvisosRepositorio(),
    );
    await avisos.cargarRadio();
    await avisos.cargar();
    final notificaciones = NotificacionesAvisosController(
      preferencias: PreferenciasAvisosRepositorio(),
      notificaciones: NotificacionesFake(),
      segundoPlano: SegundoPlanoFake(),
    );
    await notificaciones.cargar();
    final actualizaciones = await EntornoActualizaciones(
      modo: ModoActualizacion.ninguno,
    ).crear();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ConfiguracionController>.value(
          value: configuracion,
        ),
        ChangeNotifierProvider<FavoritosController>.value(value: favoritos),
        ChangeNotifierProvider<InicioController>.value(value: inicio),
        ChangeNotifierProvider<AvisosController>.value(value: avisos),
        ChangeNotifierProvider<NotificacionesAvisosController>.value(
          value: notificaciones,
        ),
        ChangeNotifierProvider<ActualizacionesController>.value(
          value: actualizaciones,
        ),
      ],
      child: MaterialApp(theme: AppTheme.claro, home: const ShellPantalla()),
    );
  }
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es_ES');
  });

  testWidgets('al volver a Inicio actualiza Ahora de las 14:00 a las 15:00', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1200, 900);
    addTearDown(tester.view.reset);
    final entorno = _EntornoShell();
    await tester.pumpWidget(await entorno.crearApp());
    await tester.pumpAndSettle();
    expect(find.text('Previsión de las 14:00'), findsOneWidget);
    expect(entorno.repositorio.llamadasHorarias, [municipioMadrid.id]);

    entorno.ahora = DateTime.utc(2026, 12, 30, 14, 5);
    await tester.tap(find.text('Avisos'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Inicio'));
    await tester.pumpAndSettle();

    expect(find.text('Previsión de las 15:00'), findsOneWidget);
    expect(find.text('Previsión de las 14:00'), findsNothing);
    expect(entorno.repositorio.llamadasHorarias, [
      municipioMadrid.id,
      municipioMadrid.id,
    ]);
  });

  testWidgets('al reanudar la app con Inicio visible actualiza a las 15:00', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1200, 900);
    addTearDown(tester.view.reset);
    final entorno = _EntornoShell();
    await tester.pumpWidget(await entorno.crearApp());
    await tester.pumpAndSettle();
    expect(find.text('Previsión de las 14:00'), findsOneWidget);
    expect(entorno.repositorio.llamadasHorarias, [municipioMadrid.id]);

    entorno.ahora = DateTime.utc(2026, 12, 30, 14, 5);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(find.text('Previsión de las 15:00'), findsOneWidget);
    expect(find.text('Previsión de las 14:00'), findsNothing);
    expect(entorno.repositorio.llamadasHorarias, [
      municipioMadrid.id,
      municipioMadrid.id,
    ]);
  });
}
