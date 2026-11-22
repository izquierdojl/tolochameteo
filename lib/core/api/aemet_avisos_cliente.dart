import 'package:http/http.dart' as http;

import 'aemet_error.dart';
import 'codificacion.dart';

class FeedAvisos {
  const FeedAvisos({
    required this.consultado,
    this.contenido,
    this.lastModified,
    this.noModificado = false,
  });

  final String? contenido;
  final String? lastModified;
  final bool noModificado;
  final DateTime consultado;
}

class AemetAvisosCliente {
  AemetAvisosCliente({
    http.Client? clienteHttp,
    this.baseUrl =
        'https://www.aemet.es/documentos_d/eltiempo/prediccion/avisos',
  }) : _http = clienteHttp ?? http.Client();

  static const _tiempoMaximo = Duration(seconds: 30);
  static const _agente =
      'TolochaMeteo/0.1 (+https://github.com/izquierdojl/tolochameteo)';

  final http.Client _http;
  final String baseUrl;

  bool get usaProxy => !Uri.parse(baseUrl).hasScheme;

  Future<FeedAvisos> descargarFeed({String? ifModifiedSince}) async {
    final respuesta = await _get(
      _uri('/rss/CAP_AFAE_ATOM.xml'),
      ifModifiedSince: ifModifiedSince,
    );
    final ahora = DateTime.now();
    if (respuesta.statusCode == 304) {
      return FeedAvisos(
        consultado: ahora,
        lastModified: respuesta.headers['last-modified'] ?? ifModifiedSince,
        noModificado: true,
      );
    }

    final cuerpo = limpiarBom(decodificarBytes(respuesta.bodyBytes));
    if (cuerpo.trimLeft().startsWith('<html') ||
        cuerpo.toLowerCase().contains('request rejected')) {
      throw const AemetError(TipoErrorAemet.rechazo);
    }
    return FeedAvisos(
      consultado: ahora,
      contenido: cuerpo,
      lastModified: respuesta.headers['last-modified'],
    );
  }

  Future<List<int>> descargarEstadoCompleto(String url) async {
    final respuesta = await _get(_resolverRecurso(url));
    return respuesta.bodyBytes;
  }

  Future<String> descargarCap(String url) async {
    final respuesta = await _get(_resolverRecurso(url));
    final cuerpo = limpiarBom(decodificarBytes(respuesta.bodyBytes));
    if (cuerpo.trimLeft().startsWith('<html')) {
      throw const AemetError(TipoErrorAemet.rechazo);
    }
    if (cuerpo.trim().isEmpty) {
      throw const AemetError(TipoErrorAemet.formato);
    }
    return cuerpo;
  }

  Uri _uri(String ruta) {
    final base = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final texto = '$base$ruta';
    final uri = Uri.parse(texto);
    return uri.hasScheme ? uri : Uri.base.resolve(texto);
  }

  Uri _resolverRecurso(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return _uri('/');
    if (!usaProxy) {
      return uri.hasScheme ? uri : _uri(url);
    }

    const prefijo = '/documentos_d/eltiempo/prediccion/avisos';
    if (uri.path.startsWith(prefijo)) {
      final ruta = uri.path.substring(prefijo.length);
      final consulta = uri.hasQuery ? '?${uri.query}' : '';
      return _uri('$ruta$consulta');
    }
    if (!uri.hasScheme) return _uri(url);
    return _uri(uri.path + (uri.hasQuery ? '?${uri.query}' : ''));
  }

  Future<http.Response> _get(Uri url, {String? ifModifiedSince}) async {
    try {
      final respuesta = await _http
          .get(
            url,
            headers: {
              'accept':
                  'application/atom+xml, application/xml, '
                  'application/json, application/gzip, */*',
              'user-agent': _agente,
              if (ifModifiedSince != null && ifModifiedSince.isNotEmpty)
                'if-modified-since': ifModifiedSince,
            },
          )
          .timeout(_tiempoMaximo);
      if (respuesta.statusCode == 304) return respuesta;
      if (respuesta.statusCode == 401 || respuesta.statusCode == 403) {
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
}
