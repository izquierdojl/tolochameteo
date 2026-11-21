import '../api/aemet_cliente.dart';
import '../api/aemet_error.dart';
import '../api/aemet_xml_cliente.dart';
import '../api/prevision_parser.dart';
import '../api/prevision_xml_parser.dart';
import '../models/municipio.dart';
import '../models/prevision.dart';
import '../utilidades/cache.dart';

class PrevisionRepositorio {
  PrevisionRepositorio({
    required AemetCliente api,
    required AemetXmlCliente xml,
  }) : _api = api,
       _xml = xml;

  final AemetCliente _api;
  final AemetXmlCliente _xml;
  final CacheTemporal<PrevisionMunicipio> _cache = CacheTemporal(
    duracion: const Duration(minutes: 10),
  );

  Future<PrevisionMunicipio> diaria(Municipio municipio) async {
    final clave =
        'diaria:${municipio.id}:${_api.puedeConsultarApi ? 'api' : 'xml'}';
    final guardada = _cache.obtener(clave);
    if (guardada != null) return guardada;

    final prevision = await _cargar(
      municipio,
      api: () async =>
          parsearDiariaJson(await _api.prediccionDiaria(municipio.id)),
      xml: () async =>
          parsearDiariaXml(await _xml.prediccionDiaria(municipio.id)),
    );
    _cache.guardar(clave, prevision);
    return prevision;
  }

  Future<PrevisionMunicipio> horaria(Municipio municipio) async {
    final clave =
        'horaria:${municipio.id}:${_api.puedeConsultarApi ? 'api' : 'xml'}';
    final guardada = _cache.obtener(clave);
    if (guardada != null) return guardada;

    final prevision = await _cargar(
      municipio,
      api: () async =>
          parsearHorariaJson(await _api.prediccionHoraria(municipio.id)),
      xml: () async =>
          parsearHorariaXml(await _xml.prediccionHoraria(municipio.id)),
    );
    _cache.guardar(clave, prevision);
    return prevision;
  }

  Future<PrevisionMunicipio> _cargar(
    Municipio municipio, {
    required Future<PrevisionMunicipio> Function() api,
    required Future<PrevisionMunicipio> Function() xml,
  }) async {
    if (_api.puedeConsultarApi) {
      try {
        return await api();
      } on AemetError {
        // La predicción pública por XML sigue disponible aunque la clave
        // falle o AEMET limite las peticiones a OpenData.
      }
    }
    try {
      return await xml();
    } on AemetError {
      rethrow;
    } on FormatException {
      throw const AemetError(TipoErrorAemet.formato);
    }
  }

  void limpiarCache() => _cache.limpiar();
}
