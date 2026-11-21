import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';

import 'aemet_error.dart';
import 'codificacion.dart';

class AemetXmlCliente {
  AemetXmlCliente({
    http.Client? clienteHttp,
    this.baseUrl = 'https://www.aemet.es/xml',
  }) : _http = clienteHttp ?? http.Client();

  static const _tiempoMaximo = Duration(seconds: 30);

  final http.Client _http;
  final String baseUrl;

  Future<XmlDocument> prediccionDiaria(String municipio) async =>
      XmlDocument.parse(
        await _texto('$baseUrl/municipios/localidad_$municipio.xml'),
      );

  Future<XmlDocument> prediccionHoraria(String municipio) async =>
      XmlDocument.parse(
        await _texto('$baseUrl/municipios_h/localidad_h_$municipio.xml'),
      );

  Future<String> _texto(String url) async {
    try {
      final uri = Uri.parse(url);
      final destino = uri.hasScheme ? uri : Uri.base.resolve(url);
      final respuesta = await _http.get(destino).timeout(_tiempoMaximo);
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
}
