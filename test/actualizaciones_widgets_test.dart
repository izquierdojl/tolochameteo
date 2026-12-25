import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tolochameteo/app/shell/shell_pantalla.dart';
import 'package:tolochameteo/app/theme/app_theme.dart';
import 'package:tolochameteo/core/api/aemet_cliente.dart';
import 'package:tolochameteo/core/api/aemet_eltiempo_cliente.dart';
import 'package:tolochameteo/core/api/aemet_xml_cliente.dart';
import 'package:tolochameteo/core/repositorios/observacion_repositorio.dart';
import 'package:tolochameteo/core/repositorios/prevision_repositorio.dart';
import 'package:tolochameteo/core/servicios/actualizaciones.dart';
import 'package:tolochameteo/core/servicios/descarga_actualizacion.dart';
import 'package:tolochameteo/features/actualizaciones/ui/actualizaciones_controller.dart';
import 'package:tolochameteo/features/actualizaciones/ui/widgets/aviso_actualizacion.dart';
import 'package:tolochameteo/features/actualizaciones/ui/widgets/tarjeta_actualizaciones.dart';
import 'package:tolochameteo/features/avisos/data/preferencias_avisos_repositorio.dart';
import 'package:tolochameteo/features/avisos/ui/notificaciones_avisos_controller.dart';
import 'package:tolochameteo/features/configuracion/data/configuracion_repositorio.dart';
import 'package:tolochameteo/features/configuracion/ui/acerca_de_pantalla.dart';
import 'package:tolochameteo/features/configuracion/ui/configuracion_controller.dart';
import 'package:tolochameteo/features/favoritos/data/favoritos_repositorio.dart';
import 'package:tolochameteo/features/favoritos/ui/favoritos_controller.dart';
import 'package:tolochameteo/features/inicio/ui/inicio_controller.dart';

import 'actualizaciones_test_helpers.dart';
import 'avisos_test_helpers.dart';
import 'notificaciones_test_helpers.dart';

Widget _montar(
  ActualizacionesController controlador,
  Widget pantalla, {
  bool oscuro = false,
}) => ChangeNotifierProvider.value(
  value: controlador,
  child: MaterialApp(
    theme: oscuro ? AppTheme.oscuro : AppTheme.claro,
    home: Scaffold(body: pantalla),
  ),
);

void main() {
  setUpAll(() => initializeDateFormatting('es_ES'));
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    PackageInfo.setMockInitialValues(
      appName: 'TolochaMeteo',
      packageName: 'com.izquierdojl.tolochameteo',
      version: '0.9.2',
      buildNumber: '16',
      buildSignature: '',
    );
  });

  Future<ActualizacionesController> conVersionNueva(
    EntornoActualizaciones entorno,
  ) async {
    entorno.servicio.release = releaseDemo('0.10.0');
    final controlador = await entorno.crear();
    await controlador.comprobarAlAbrir();
    return controlador;
  }

  for (final (nombre, tamano, oscuro) in [
    ('móvil claro', const Size(360, 740), false),
    ('móvil oscuro', const Size(360, 740), true),
    ('escritorio', const Size(1200, 800), false),
  ]) {
    testWidgets('el shell muestra el aviso sin bloquear: $nombre', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = tamano;
      addTearDown(tester.view.reset);
      final cliente = AemetCliente();
      final configuracion = ConfiguracionController(
        repositorio: ConfiguracionRepositorio(),
        cliente: cliente,
        apiBaseDirecta: 'https://opendata.aemet.es/opendata/api',
      );
      await configuracion.cargar();
      final favoritos = FavoritosController(
        repositorio: FavoritosRepositorio(),
      );
      await favoritos.cargar();
      final avisos = await crearControladorAvisos(
        repositorio: RepositorioAvisosFake(),
      );
      final notificaciones = NotificacionesAvisosController(
        preferencias: PreferenciasAvisosRepositorio(),
        notificaciones: NotificacionesFake(),
        segundoPlano: SegundoPlanoFake(),
      );
      final controlador = await conVersionNueva(EntornoActualizaciones());
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: configuracion),
            ChangeNotifierProvider.value(value: favoritos),
            ChangeNotifierProvider.value(value: avisos),
            ChangeNotifierProvider.value(value: notificaciones),
            ChangeNotifierProvider.value(value: controlador),
            ChangeNotifierProvider(
              create: (_) => InicioController(
                favoritos: favoritos,
                prevision: PrevisionRepositorio(
                  api: cliente,
                  xml: AemetXmlCliente(),
                ),
                observacion: ObservacionRepositorio(
                  api: cliente,
                  eltiempo: AemetEltiempoCliente(),
                ),
                configuracion: configuracion,
              ),
            ),
          ],
          child: MaterialApp(
            theme: oscuro ? AppTheme.oscuro : AppTheme.claro,
            home: const ShellPantalla(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Hay una versión nueva: 0.10.0 (63,6 MB)'),
        findsOneWidget,
      );
      expect(find.text('Empieza por un favorito'), findsOneWidget);
      await tester.tap(find.text('Ahora no'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Hay una versión nueva'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('el diálogo muestra progreso y se cierra al cancelar', (
    tester,
  ) async {
    final entorno = EntornoActualizaciones();
    entorno.descargador.alDescargar = (cancelacion, progreso) async {
      progreso?.call(31784429, 63568858);
      await cancelacion.senal;
      throw const ErrorDescarga(MotivoDescarga.cancelada);
    };
    final controlador = await conVersionNueva(entorno);
    await tester.pumpWidget(_montar(controlador, const AvisoActualizacion()));
    await tester.tap(find.text('Actualizar'));
    await tester.pumpAndSettle();
    expect(find.text('Descargando 50 % de 63,6 MB'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(entorno.instalador.abiertos, isEmpty);
    expect(find.text('Actualizar'), findsOneWidget);
  });

  testWidgets('el diálogo guía el permiso, el error y la instalación', (
    tester,
  ) async {
    final entorno = EntornoActualizaciones();
    entorno.instalador.permitido = false;
    final controlador = await conVersionNueva(entorno);
    await tester.pumpWidget(_montar(controlador, const AvisoActualizacion()));
    await tester.tap(find.text('Actualizar'));
    await tester.pumpAndSettle();
    expect(find.textContaining('necesita tu permiso'), findsOneWidget);
    await tester.tap(find.text('Abrir ajustes'));
    expect(entorno.instalador.permisosPedidos, 1);

    entorno.instalador.permitido = true;
    entorno.descargador.alDescargar = (_, _) async =>
        throw const ErrorDescarga(MotivoDescarga.huella);
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();
    expect(find.textContaining('no coincide'), findsOneWidget);

    entorno.descargador.alDescargar = null;
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Confirma la instalación'), findsOneWidget);
    expect(entorno.instalador.abiertos, hasLength(1));
    await tester.tap(find.text('Cerrar'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('escritorio abre la release o muestra la dirección', (
    tester,
  ) async {
    final entorno = EntornoActualizaciones(modo: ModoActualizacion.enlazar);
    final controlador = await conVersionNueva(entorno);
    await tester.pumpWidget(_montar(controlador, const AvisoActualizacion()));
    expect(find.text('Hay una versión nueva: 0.10.0'), findsOneWidget);
    await tester.tap(find.text('Ver descarga'));
    await tester.pumpAndSettle();
    expect(entorno.enlaces, hasLength(1));
    expect(find.byType(AlertDialog), findsNothing);

    entorno.enlaceCorrecto = false;
    await tester.tap(find.text('Ver descarga'));
    await tester.pumpAndSettle();
    expect(find.textContaining('/releases/tag/v0.10.0'), findsOneWidget);
  });

  testWidgets('Acerca de comprueba a mano y explica la consulta', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(500, 2400);
    addTearDown(tester.view.reset);
    final entorno = EntornoActualizaciones();
    final controlador = await entorno.crear();
    await tester.pumpWidget(_montar(controlador, const AcercaDePantalla()));
    await tester.pumpAndSettle();
    expect(find.textContaining('consulta en GitHub'), findsOneWidget);

    await tester.tap(find.text('Comprobar actualizaciones'));
    await tester.pumpAndSettle();
    expect(find.text(FalloConsulta.red.mensaje), findsOneWidget);

    entorno.servicio.release = releaseDemo('0.9.2');
    await tester.tap(find.text('Comprobar actualizaciones'));
    await tester.pumpAndSettle();
    expect(find.text('Ya tienes la última versión.'), findsOneWidget);

    entorno.servicio.release = releaseDemo('0.10.0');
    await tester.tap(find.text('Comprobar actualizaciones'));
    await tester.pumpAndSettle();
    expect(find.text('Versión 0.10.0 disponible (63,6 MB)'), findsOneWidget);
    expect(find.text('Actualizar'), findsOneWidget);
  });

  testWidgets('Ajustes guarda la preferencia', (tester) async {
    final entorno = EntornoActualizaciones();
    final controlador = await entorno.crear();
    await tester.pumpWidget(
      _montar(controlador, const TarjetaActualizaciones()),
    );
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(controlador.automatica, isFalse);
    expect((await entorno.crear()).automatica, isFalse);
  });

  testWidgets('iOS y web no muestran controles', (tester) async {
    final controlador = await controladorSinActualizaciones();
    await tester.pumpWidget(
      _montar(controlador, const TarjetaActualizaciones()),
    );
    expect(find.byType(Switch), findsNothing);
    await tester.pumpWidget(_montar(controlador, const AcercaDePantalla()));
    await tester.pumpAndSettle();
    expect(find.text('Comprobar actualizaciones'), findsNothing);
    expect(find.textContaining('consulta en GitHub'), findsNothing);
  });
}
