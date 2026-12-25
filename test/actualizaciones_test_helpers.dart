import 'package:shared_preferences/shared_preferences.dart';
import 'package:tolochameteo/core/models/version_release.dart';
import 'package:tolochameteo/core/servicios/actualizaciones.dart';
import 'package:tolochameteo/core/servicios/descarga_actualizacion.dart';
import 'package:tolochameteo/core/servicios/instalador.dart';
import 'package:tolochameteo/features/actualizaciones/data/actualizaciones_repositorio.dart';
import 'package:tolochameteo/features/actualizaciones/ui/actualizaciones_controller.dart';

const huellaDemo =
    '59784a0b04e079bbb6155326d1db2bdf8b03413506b39eb9602dfbc91d638678';

Map<String, Object?> releaseJson(
  String version, {
  bool conApk = true,
  Object? digest = 'sha256:$huellaDemo',
  String base = repositorioReleases,
}) => {
  'tag_name': 'v$version',
  'html_url': '$base/releases/tag/v$version',
  'draft': false,
  'prerelease': false,
  'assets': [
    {'name': 'SHA256SUMS.txt', 'size': 1538},
    if (conApk)
      {
        'name': nombreApkRelease,
        'browser_download_url':
            '$base/releases/download/v$version/$nombreApkRelease',
        'size': 63568858,
        'digest': digest,
      },
  ],
};

VersionRelease releaseDemo(String version, {bool conApk = true}) =>
    VersionRelease.desdeJson(releaseJson(version, conApk: conApk))!;

class ServicioActualizacionesFake implements ServicioActualizaciones {
  VersionRelease? release;
  FalloConsulta fallo = FalloConsulta.red;
  int consultas = 0;

  @override
  Future<VersionRelease> ultimaRelease() async {
    consultas++;
    return release ?? (throw ErrorConsultaActualizacion(fallo));
  }
}

class DescargadorFake implements DescargadorActualizacion {
  Future<String> Function(CancelacionDescarga, ProgresoDescarga?)? alDescargar;
  int descargas = 0;
  int limpiezas = 0;

  @override
  Future<String> descargar(
    ApkRelease apk, {
    required CancelacionDescarga cancelacion,
    ProgresoDescarga? progreso,
  }) async {
    descargas++;
    return await alDescargar?.call(cancelacion, progreso) ?? '/cache/app.apk';
  }

  @override
  Future<void> limpiar() async => limpiezas++;
}

class InstaladorFake implements ServicioInstalador {
  bool permitido = true;
  bool abre = true;
  int permisosPedidos = 0;
  final List<String> abiertos = [];

  @override
  Future<bool> puedeInstalar() async => permitido;

  @override
  Future<bool> pedirPermiso() async {
    permisosPedidos++;
    return true;
  }

  @override
  Future<bool> abrirInstalador(String ruta) async {
    abiertos.add(ruta);
    return abre;
  }
}

class EntornoActualizaciones {
  EntornoActualizaciones({
    this.modo = ModoActualizacion.instalar,
    this.instalada = '0.9.2',
  });

  final ModoActualizacion modo;
  final String instalada;
  final servicio = ServicioActualizacionesFake();
  final descargador = DescargadorFake();
  final instalador = InstaladorFake();
  final List<Uri> enlaces = [];
  bool enlaceCorrecto = true;
  DateTime ahora = DateTime(2026, 12, 25, 12);

  Future<ActualizacionesController> crear() async {
    final controlador = ActualizacionesController(
      modo: modo,
      versionInstalada: instalada,
      repositorio: ActualizacionesRepositorio(),
      servicio: servicio,
      descargador: descargador,
      instalador: instalador,
      abrirEnlace: (enlace) async {
        enlaces.add(enlace);
        return enlaceCorrecto;
      },
      ahora: () => ahora,
    );
    await controlador.cargar();
    return controlador;
  }
}

Future<ActualizacionesController> controladorSinActualizaciones() {
  SharedPreferences.setMockInitialValues({});
  return EntornoActualizaciones(modo: ModoActualizacion.ninguno).crear();
}
