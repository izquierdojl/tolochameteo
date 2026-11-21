import 'dart:convert';

import 'package:http/http.dart' as http;

import 'aemet_error.dart';
import 'codificacion.dart';

class AemetCliente {
  AemetCliente({
    http.Client? clienteHttp,
    this.apiKey = '',
    this.baseUrl = 'https://opendata.aemet.es/opendata/api',
    this.baseUrlDatos = '',
    this.token = '',
    this.claveEnServidor = false,
  }) : _http = clienteHttp ?? http.Client();

  static const _tiempoMaximo = Duration(seconds: 30);

  final http.Client _http;
  String baseUrl;
  String baseUrlDatos;
  String token;
  bool claveEnServidor;
  String apiKey;

  bool get tieneClave => apiKey.trim().isNotEmpty;
  bool get puedeConsultarApi => claveEnServidor || tieneClave;
  bool get usaProxy => !Uri.parse(baseUrl).hasScheme;

  static bool tieneFormatoDeClave(String clave) {
    final limpia = clave.trim();
    if (limpia.isEmpty) return false;
    if (RegExp(r'\s').hasMatch(limpia)) return false;
    final partes = limpia.split('.');
    return limpia.startsWith('eyJ') &&
        partes.length == 3 &&
        partes.every((parte) => parte.isNotEmpty);
  }

  Future<List<dynamic>> prediccionDiaria(String municipio) =>
      _datos('/prediccion/especifica/municipio/diaria/$municipio');

  Future<List<dynamic>> prediccionHoraria(String municipio) =>
      _datos('/prediccion/especifica/municipio/horaria/$municipio');

  Future<List<dynamic>> observacionEstacion(String idema) =>
      _datos('/observacion/convencional/datos/estacion/$idema');

  Future<List<dynamic>> observacionTodas() =>
      _datos('/observacion/convencional/todas');

  Future<List<dynamic>> climatologiaDiaria(
    String idema,
    DateTime desde,
    DateTime hasta,
  ) {
    final inicio = _fechaApi(desde);
    final fin = _fechaApi(hasta);
    return _datos(
      '/valores/climatologicos/diarios/datos/fechaini/$inicio/'
      'fechafin/$fin/estacion/$idema',
    );
  }

  Future<List<dynamic>> maestroMunicipios() => _datos('/maestro/municipios');

  Future<void> probarClave() =>
      _datos('/prediccion/especifica/municipio/diaria/28079');

  String _fechaApi(DateTime fecha) {
    final texto =
        '${fecha.year.toString().padLeft(4, '0')}-'
        '${fecha.month.toString().padLeft(2, '0')}-'
        '${fecha.day.toString().padLeft(2, '0')}T00:00:00UTC';
    return Uri.encodeComponent(texto);
  }

  Future<List<dynamic>> _datos(String ruta) {
    if (claveEnServidor) {
      return _solicitarDatos(ruta, null);
    }
    final clave = apiKey.trim();
    if (clave.isEmpty) {
      throw const AemetError(TipoErrorAemet.sinClave);
    }
    if (!tieneFormatoDeClave(clave)) {
      throw const AemetError(TipoErrorAemet.claveInvalida);
    }
    return _solicitarDatos(ruta, clave);
  }

  Future<List<dynamic>> _solicitarDatos(String ruta, String? clave) async {
    var uri = _uri(ruta);
    if (clave != null) {
      uri = uri.replace(queryParameters: {'api_key': clave});
    }
    final respuesta = await _get(uri);
    final cuerpo = limpiarBom(decodificarBytes(respuesta.bodyBytes));
    if (cuerpo.trimLeft().startsWith('<')) {
      throw const AemetError(TipoErrorAemet.rechazo);
    }

    dynamic sobre;
    try {
      sobre = jsonDecode(cuerpo);
    } on FormatException {
      throw const AemetError(TipoErrorAemet.formato);
    }

    if (sobre is List) return sobre;
    if (sobre is! Map<String, dynamic>) {
      throw const AemetError(TipoErrorAemet.formato);
    }

    final estado = _entero(sobre['estado']);
    if (estado != null && estado != 200) {
      throw _errorEstado(estado, sobre['descripcion']?.toString());
    }

    final datosUrl = sobre['datos']?.toString();
    if (datosUrl == null || datosUrl.isEmpty) {
      throw const AemetError(TipoErrorAemet.formato);
    }

    final respuestaDatos = await _get(_uriDatos(datosUrl));
    final textoDatos = limpiarBom(decodificarBytes(respuestaDatos.bodyBytes));
    if (textoDatos.trimLeft().startsWith('<')) {
      throw const AemetError(TipoErrorAemet.rechazo);
    }
    if (textoDatos.trim().isEmpty) {
      throw const AemetError(TipoErrorAemet.formato);
    }

    dynamic datos;
    try {
      datos = jsonDecode(textoDatos);
    } on FormatException {
      throw const AemetError(TipoErrorAemet.formato);
    }
    if (datos is List) return datos;
    if (datos is Map<String, dynamic>) return [datos];
    throw const AemetError(TipoErrorAemet.formato);
  }

  Uri _uri(String ruta) {
    final base = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final texto = '$base$ruta';
    final uri = Uri.parse(texto);
    if (uri.hasScheme) return uri;
    return Uri.base.resolve(texto);
  }

  Uri _uriDatos(String datosUrl) {
    final uri = Uri.tryParse(
      datosUrl.startsWith('http') ? datosUrl : 'https://$datosUrl',
    );
    if (uri == null) {
      return _uri('/');
    }

    if (baseUrlDatos.isNotEmpty) {
      final base = baseUrlDatos.endsWith('/')
          ? baseUrlDatos.substring(0, baseUrlDatos.length - 1)
          : baseUrlDatos;
      final consulta = uri.hasQuery ? '?${uri.query}' : '';
      if (uri.path.startsWith('/opendata/api')) {
        final ruta = uri.path.substring('/opendata/api'.length);
        return _resolverUri('$base$ruta$consulta');
      }
      if (uri.path.startsWith('/opendata/sh')) {
        final ruta = uri.path.substring('/opendata/sh'.length);
        return _resolverUri('$base$ruta$consulta');
      }
    }

    if (!usaProxy) return uri;
    final proxySh = baseUrl.endsWith('-api')
        ? '${baseUrl.substring(0, baseUrl.length - 4)}-sh'
        : '/aemet-sh';
    if (uri.path.startsWith('/opendata/api')) {
      final ruta = uri.path.substring('/opendata/api'.length);
      final consulta = uri.hasQuery ? '?${uri.query}' : '';
      return _uri('$ruta$consulta');
    }
    if (uri.path.startsWith('/opendata/sh')) {
      final ruta = uri.path.substring('/opendata/sh'.length);
      final consulta = uri.hasQuery ? '?${uri.query}' : '';
      return _resolverUri('$proxySh$ruta$consulta');
    }
    return uri;
  }

  Uri _resolverUri(String texto) {
    final uri = Uri.parse(texto);
    return uri.hasScheme ? uri : Uri.base.resolve(texto);
  }

  Future<http.Response> _get(Uri url) async {
    try {
      final cabeceras = <String, String>{
        'accept': 'application/json',
        if (token.trim().isNotEmpty) 'x-tolocha-token': token.trim(),
      };
      final respuesta = await _http
          .get(url, headers: cabeceras)
          .timeout(_tiempoMaximo);
      if (respuesta.statusCode == 401 || respuesta.statusCode == 403) {
        if (respuesta.headers['x-tolocha-error'] == 'token') {
          throw const AemetError(TipoErrorAemet.tokenServidor);
        }
        throw const AemetError(TipoErrorAemet.noAutorizado);
      }
      if (respuesta.statusCode == 404) {
        throw const AemetError(TipoErrorAemet.noEncontrado);
      }
      if (respuesta.statusCode == 429) {
        throw const AemetError(TipoErrorAemet.limite);
      }
      if (respuesta.statusCode < 200 || respuesta.statusCode >= 300) {
        throw AemetError(
          TipoErrorAemet.desconocido,
          'AEMET respondió con el código ${respuesta.statusCode}.',
        );
      }
      return respuesta;
    } on AemetError {
      rethrow;
    } on Exception catch (error) {
      throw AemetError(TipoErrorAemet.red, error.toString());
    }
  }

  AemetError _errorEstado(int estado, String? descripcion) => switch (estado) {
    401 || 403 => const AemetError(TipoErrorAemet.noAutorizado),
    404 => const AemetError(TipoErrorAemet.noEncontrado),
    429 => const AemetError(TipoErrorAemet.limite),
    _ => AemetError(
      TipoErrorAemet.desconocido,
      descripcion ?? 'AEMET devolvió el estado $estado.',
    ),
  };

  int? _entero(Object? valor) {
    if (valor is int) return valor;
    if (valor is num) return valor.toInt();
    return int.tryParse(valor?.toString() ?? '');
  }
}
