import '../api/aemet_cliente.dart';
import '../api/aemet_eltiempo_cliente.dart';
import '../api/aemet_error.dart';
import '../api/resumen_diario_parser.dart';
import '../models/observacion.dart';
import '../models/resumen_diario.dart';
import '../utilidades/cache.dart';

class ObservacionRepositorio {
  ObservacionRepositorio({
    required AemetCliente api,
    AemetEltiempoCliente? eltiempo,
    DateTime Function()? reloj,
  }) : _api = api,
       _eltiempo = eltiempo,
       _reloj = reloj ?? DateTime.now;

  static const retrasoPublicacionAemet = Duration(days: 4);

  final AemetCliente _api;
  final AemetEltiempoCliente? _eltiempo;
  final DateTime Function() _reloj;
  final CacheTemporal<List<Observacion>> _cacheObservaciones = CacheTemporal(
    duracion: const Duration(minutes: 5),
  );
  final CacheTemporal<List<ObservacionDiaria>> _cacheClimatologia =
      CacheTemporal(duracion: const Duration(minutes: 30));
  final CacheTemporal<ResumenDiarioEstacion> _cacheResumen = CacheTemporal(
    duracion: const Duration(minutes: 10),
  );

  Future<List<Observacion>> estacion(String idema) async {
    if (!_api.puedeConsultarApi) {
      throw const AemetError(TipoErrorAemet.sinClave);
    }
    final guardadas = _cacheObservaciones.obtener(idema);
    if (guardadas != null) return guardadas;

    final datos = await _api.observacionEstacion(idema);
    final observaciones =
        datos
            .whereType<Map<String, dynamic>>()
            .map(Observacion.desdeJson)
            .toList()
          ..sort((a, b) => a.fecha.compareTo(b.fecha));
    _cacheObservaciones.guardar(idema, observaciones);
    return observaciones;
  }

  Future<List<ObservacionDiaria>> climatologia(
    String idema, {
    int dias = 7,
  }) async {
    if (!_api.puedeConsultarApi) {
      throw const AemetError(TipoErrorAemet.sinClave);
    }
    final clave = '$idema:$dias';
    final guardadas = _cacheClimatologia.obtener(clave);
    if (guardadas != null) return guardadas;

    final hasta = _reloj();
    final desde = hasta.subtract(
      Duration(days: dias - 1) +
          retrasoPublicacionAemet +
          const Duration(days: 2),
    );
    final datos = await _api.climatologiaDiaria(idema, desde, hasta);
    final valores =
        datos
            .whereType<Map<String, dynamic>>()
            .map(ObservacionDiaria.desdeJson)
            .toList()
          ..sort((a, b) => a.fecha.compareTo(b.fecha));
    final recortados = valores.length > dias
        ? valores.sublist(valores.length - dias)
        : valores;
    _cacheClimatologia.guardar(clave, recortados);
    return recortados;
  }

  Future<ResumenDiarioEstacion> resumenReciente(String idema) async {
    final guardado = _cacheResumen.obtener(idema);
    if (guardado != null) return guardado;

    final cliente = _eltiempo;
    if (cliente == null) {
      throw const AemetError(
        TipoErrorAemet.desconocido,
        'El resumen diario no está configurado.',
      );
    }
    final texto = await cliente.resumenDiarioEstacion(idema);
    final resumen = parseResumenDiario(texto);
    _cacheResumen.guardar(idema, resumen);
    return resumen;
  }

  void limpiarCache() {
    _cacheObservaciones.limpiar();
    _cacheClimatologia.limpiar();
    _cacheResumen.limpiar();
  }
}
