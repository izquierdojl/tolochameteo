import 'package:http/http.dart' as http;

import 'aemet_error.dart';
import 'codificacion.dart';

class AemetEltiempoCliente {
  AemetEltiempoCliente({
    http.Client? clienteHttp,
    this.baseUrl = 'https://www.aemet.es/es/api-eltiempo',
  }) : _http = clienteHttp ?? http.Client();

  static const _tiempoMaximo = Duration(seconds: 20);

  final http.Client _http;
  final String baseUrl;

  Future<String> resumenDiarioEstacion(String idema) async {
    final ruta = '/udat/tablas-graficas/diario/9/${Uri.encodeComponent(idema)}';
    try {
      final respuesta = await _http.get(_uri(ruta)).timeout(_tiempoMaximo);
      if (respuesta.statusCode == 404) {
        throw const AemetError(TipoErrorAemet.noEncontrado);
      }
      if (respuesta.statusCode < 200 || respuesta.statusCode >= 300) {
        throw AemetError(
          TipoErrorAemet.desconocido,
          'AEMET respondió con el código ${respuesta.statusCode}.',
        );
      }
      return limpiarBom(decodificarBytes(respuesta.bodyBytes));
    } on AemetError {
      rethrow;
    } on Exception catch (error) {
      throw AemetError(TipoErrorAemet.red, error.toString());
    }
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
}
