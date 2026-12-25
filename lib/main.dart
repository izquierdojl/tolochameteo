import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'app/shell/shell_pantalla.dart';
import 'app/theme/app_theme.dart';
import 'core/api/aemet_avisos_cliente.dart';
import 'core/api/aemet_cliente.dart';
import 'core/api/aemet_eltiempo_cliente.dart';
import 'core/api/aemet_xml_cliente.dart';
import 'core/catalogos/catalogo.dart';
import 'core/repositorios/observacion_repositorio.dart';
import 'core/repositorios/prevision_repositorio.dart';
import 'core/servicios/actualizaciones.dart';
import 'core/servicios/descarga_actualizacion.dart';
import 'core/servicios/instalador.dart';
import 'core/servicios/notificaciones_plugin.dart';
import 'core/servicios/radar.dart';
import 'core/servicios/ubicacion.dart';
import 'features/actualizaciones/data/actualizaciones_repositorio.dart';
import 'features/actualizaciones/ui/actualizaciones_controller.dart';
import 'features/avisos/data/avisos_repositorio.dart';
import 'features/avisos/data/configuracion_avisos_repositorio.dart';
import 'features/avisos/data/estado_notificaciones_repositorio.dart';
import 'features/avisos/data/notificador_avisos.dart';
import 'features/avisos/data/preferencias_avisos_repositorio.dart';
import 'features/avisos/data/segundo_plano.dart';
import 'features/avisos/data/tarea_segundo_plano.dart';
import 'features/avisos/ui/avisos_controller.dart';
import 'features/avisos/ui/notificaciones_avisos_controller.dart';
import 'features/configuracion/data/configuracion_repositorio.dart';
import 'features/configuracion/ui/configuracion_controller.dart';
import 'features/estaciones/ui/observacion_controller.dart';
import 'features/explorar/ui/explorar_controller.dart';
import 'features/favoritos/data/favoritos_repositorio.dart';
import 'features/favoritos/ui/favoritos_controller.dart';
import 'features/inicio/ui/inicio_controller.dart';
import 'features/prevision/ui/prevision_controller.dart';

const _aemetApiBase = String.fromEnvironment(
  'AEMET_API_BASE',
  defaultValue: 'https://opendata.aemet.es/opendata/api',
);
const _aemetXmlBase = String.fromEnvironment(
  'AEMET_XML_BASE',
  defaultValue: 'https://www.aemet.es/xml',
);
const _aemetEltiempoBase = String.fromEnvironment(
  'AEMET_ELTIEMPO_BASE',
  defaultValue: 'https://www.aemet.es/es/api-eltiempo',
);
const _aemetAvisosBase = String.fromEnvironment(
  'AEMET_AVISOS_BASE',
  defaultValue: 'https://www.aemet.es/documentos_d/eltiempo/prediccion/avisos',
);
const _aemetServidorUrl = String.fromEnvironment(
  'AEMET_SERVER_URL',
  defaultValue: 'https://meteo.jlizquierdo.com',
);
const _proxyToken = String.fromEnvironment('PROXY_TOKEN', defaultValue: '');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('es_ES');

  final cliente = AemetCliente(baseUrl: _aemetApiBase);
  final xml = AemetXmlCliente(baseUrl: _aemetXmlBase);
  final eltiempo = AemetEltiempoCliente(baseUrl: _aemetEltiempoBase);
  final avisosCliente = AemetAvisosCliente(baseUrl: _aemetAvisosBase);
  final configuracion = ConfiguracionController(
    repositorio: ConfiguracionRepositorio(),
    cliente: cliente,
    apiBaseDirecta: _aemetApiBase,
    servidorPorDefecto: _aemetServidorUrl,
    tokenPorDefecto: _proxyToken,
  );
  final favoritos = FavoritosController(repositorio: FavoritosRepositorio());
  final catalogo = Catalogo();

  await Future.wait([
    configuracion.cargar(),
    favoritos.cargar(),
    catalogo.cargar(),
  ]);

  final previsionRepositorio = PrevisionRepositorio(api: cliente, xml: xml);
  final observacionRepositorio = ObservacionRepositorio(
    api: cliente,
    eltiempo: eltiempo,
  );
  final prevision = PrevisionController(repositorio: previsionRepositorio);
  final observacion = ObservacionController(
    repositorio: observacionRepositorio,
  );
  final inicio = InicioController(
    favoritos: favoritos,
    prevision: previsionRepositorio,
    observacion: observacionRepositorio,
    configuracion: configuracion,
  );
  final explorar = ExplorarController(
    catalogo: catalogo,
    ubicacion: ServicioUbicacion(),
    favoritos: favoritos,
  );
  final mapas = MapasController(
    rainViewer: RainViewerCliente(),
    aemet: AemetRadarCliente(baseUrl: _aemetEltiempoBase),
  );
  await inicializarSegundoPlano();
  final notificaciones = NotificacionesAvisosPlugin();
  await notificaciones.inicializar();
  final preferenciasAvisos = PreferenciasAvisosRepositorio();
  final notificador = NotificadorAvisos(
    preferencias: preferenciasAvisos,
    estado: EstadoNotificacionesRepositorio(),
    notificaciones: notificaciones,
  );
  final avisos = AvisosController(
    repositorio: AvisosRepositorio(cliente: avisosCliente),
    favoritos: favoritos,
    configuracion: ConfiguracionAvisosRepositorio(),
    notificador: notificador,
  );
  await avisos.cargarRadio();
  final notificacionesController = NotificacionesAvisosController(
    preferencias: preferenciasAvisos,
    notificaciones: notificaciones,
    segundoPlano: ServicioSegundoPlanoWorkmanager(),
  );
  await notificacionesController.cargar();
  final actualizaciones = ActualizacionesController(
    modo: modoActualizacion(web: kIsWeb, plataforma: defaultTargetPlatform),
    versionInstalada: (await PackageInfo.fromPlatform()).version,
    repositorio: ActualizacionesRepositorio(),
    servicio: ServicioActualizacionesGitHub(),
    descargador: crearDescargadorActualizacion(),
    instalador: const ServicioInstaladorAndroid(),
    abrirEnlace: (enlace) =>
        launchUrl(enlace, mode: LaunchMode.externalApplication),
  );
  await actualizaciones.cargar();

  runApp(
    TolochaMeteoApp(
      configuracion: configuracion,
      favoritos: favoritos,
      prevision: prevision,
      observacion: observacion,
      inicio: inicio,
      explorar: explorar,
      mapas: mapas,
      avisos: avisos,
      notificaciones: notificacionesController,
      actualizaciones: actualizaciones,
    ),
  );
  unawaited(avisos.cargar());
  unawaited(actualizaciones.comprobarAlAbrir());
}

class TolochaMeteoApp extends StatelessWidget {
  const TolochaMeteoApp({
    super.key,
    required this.configuracion,
    required this.favoritos,
    required this.prevision,
    required this.observacion,
    required this.inicio,
    required this.explorar,
    required this.mapas,
    required this.avisos,
    required this.notificaciones,
    required this.actualizaciones,
  });

  final ConfiguracionController configuracion;
  final FavoritosController favoritos;
  final PrevisionController prevision;
  final ObservacionController observacion;
  final InicioController inicio;
  final ExplorarController explorar;
  final MapasController mapas;
  final AvisosController avisos;
  final NotificacionesAvisosController notificaciones;
  final ActualizacionesController actualizaciones;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: configuracion),
        ChangeNotifierProvider.value(value: favoritos),
        ChangeNotifierProvider.value(value: prevision),
        ChangeNotifierProvider.value(value: observacion),
        ChangeNotifierProvider.value(value: inicio),
        ChangeNotifierProvider.value(value: explorar),
        ChangeNotifierProvider.value(value: mapas),
        ChangeNotifierProvider.value(value: avisos),
        ChangeNotifierProvider.value(value: notificaciones),
        ChangeNotifierProvider.value(value: actualizaciones),
      ],
      child: Consumer<ConfiguracionController>(
        builder: (context, config, _) => MaterialApp(
          title: 'TolochaMeteo',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.claro,
          darkTheme: AppTheme.oscuro,
          themeMode: config.tema,
          locale: const Locale('es', 'ES'),
          supportedLocales: const [Locale('es', 'ES')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: const ShellPantalla(),
        ),
      ),
    );
  }
}
