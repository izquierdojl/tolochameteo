import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tolochameteo/core/api/aemet_avisos_cliente.dart';
import 'package:tolochameteo/core/api/aemet_error.dart';

void main() {
  test('descarga el feed y conserva last-modified', () async {
    late http.Request peticion;
    final cliente = AemetAvisosCliente(
      clienteHttp: MockClient((request) async {
        peticion = request;
        return http.Response(
          '<feed/>',
          200,
          headers: {'last-modified': 'Sun, 22 Nov 2026 08:02:28 GMT'},
        );
      }),
    );

    final feed = await cliente.descargarFeed();

    expect(feed.contenido, '<feed/>');
    expect(feed.noModificado, isFalse);
    expect(feed.lastModified, 'Sun, 22 Nov 2026 08:02:28 GMT');
    expect(
      peticion.url.path,
      '/documentos_d/eltiempo/prediccion/avisos/rss/CAP_AFAE_ATOM.xml',
    );
    expect(peticion.headers['user-agent'], contains('TolochaMeteo'));
    expect(peticion.headers['accept'], contains('atom'));
  });

  test('un 304 no descarga contenido y conserva la fecha', () async {
    final cliente = AemetAvisosCliente(
      clienteHttp: MockClient(
        (request) async => http.Response(
          '',
          304,
          headers: {'last-modified': 'Sun, 22 Nov 2026 08:02:28 GMT'},
        ),
      ),
    );

    final feed = await cliente.descargarFeed(
      ifModifiedSince: 'Sun, 22 Nov 2026 08:02:28 GMT',
    );

    expect(feed.noModificado, isTrue);
    expect(feed.contenido, isNull);
    expect(feed.lastModified, 'Sun, 22 Nov 2026 08:02:28 GMT');
  });

  test('traduce 429 a límite de peticiones', () async {
    final cliente = AemetAvisosCliente(
      clienteHttp: MockClient((_) async => http.Response('', 429)),
    );

    expect(
      () => cliente.descargarFeed(),
      throwsA(
        isA<AemetError>().having(
          (error) => error.tipo,
          'tipo',
          TipoErrorAemet.limite,
        ),
      ),
    );
  });

  test('traduce un fallo de red a AemetError.red', () async {
    final cliente = AemetAvisosCliente(
      clienteHttp: MockClient((_) async => throw Exception('sin red')),
    );

    expect(
      () => cliente.descargarCap('https://www.aemet.es/aviso.xml'),
      throwsA(
        isA<AemetError>().having(
          (error) => error.tipo,
          'tipo',
          TipoErrorAemet.red,
        ),
      ),
    );
  });

  test('devuelve los bytes del estado completo sin alterarlos', () async {
    final bytes = <int>[0x1f, 0x8b, 8, 0, 0, 0];
    final cliente = AemetAvisosCliente(
      clienteHttp: MockClient((_) async => http.Response.bytes(bytes, 200)),
    );

    expect(
      await cliente.descargarEstadoCompleto(
        'https://www.aemet.es/estado.tar.gz',
      ),
      bytes,
    );
  });

  test('mapea un CAP absoluto al proxy cuando la base es relativa', () async {
    late Uri uri;
    final cliente = AemetAvisosCliente(
      baseUrl: '/aemet-avisos',
      clienteHttp: MockClient((request) async {
        uri = request.url;
        return http.Response('<alert/>', 200);
      }),
    );

    await cliente.descargarCap(
      'https://www.aemet.es/documentos_d/eltiempo/prediccion/avisos/cap/'
      'Z_CAP_20261122080229_AFAZ663901COCO2211.xml',
    );

    expect(
      uri.path,
      '/aemet-avisos/cap/Z_CAP_20261122080229_AFAZ663901COCO2211.xml',
    );
  });

  test('usa la URL absoluta de AEMET cuando la base es absoluta', () async {
    late Uri uri;
    final cliente = AemetAvisosCliente(
      clienteHttp: MockClient((request) async {
        uri = request.url;
        return http.Response('<alert/>', 200);
      }),
    );

    await cliente.descargarCap(
      'https://www.aemet.es/documentos_d/eltiempo/prediccion/avisos/cap/'
      'aviso.xml',
    );

    expect(uri.toString(), contains('https://www.aemet.es/'));
    expect(uri.path, contains('/documentos_d/eltiempo/prediccion/avisos/'));
  });

  test('detecta una página HTML de rechazo', () async {
    final cliente = AemetAvisosCliente(
      clienteHttp: MockClient(
        (_) async =>
            http.Response('<html><title>Request Rejected</title></html>', 200),
      ),
    );

    expect(
      () => cliente.descargarFeed(),
      throwsA(
        isA<AemetError>().having(
          (error) => error.tipo,
          'tipo',
          TipoErrorAemet.rechazo,
        ),
      ),
    );
  });
}
