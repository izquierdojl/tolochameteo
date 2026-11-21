import '../api/aemet_cliente.dart';
import '../api/aemet_error.dart';
import '../models/observacion.dart';
import '../utilidades/cache.dart';

class ObservacionRepositorio {
  ObservacionRepositorio({
    required AemetCliente api,
    DateTime Function()? reloj,
  }) : _api = api,
       _reloj = reloj ?? DateTime.now;

  static const retrasoPublicacionAemet = Duration(days: 4);

  final AemetCliente _api;
  final DateTime Function() _reloj;
  final CacheTemporal<List<Observacion>> _cacheObservaciones = CacheTemporal(
    duracion: const Duration(minutes: 5),
  );
  final CacheTemporal<List<ObservacionDiaria>> _cacheClimatologia =
      CacheTemporal(duracion: const Duration(minutes: 30));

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

  void limpiarCache() {
    _cacheObservaciones.limpiar();
    _cacheClimatologia.limpiar();
  }
}
