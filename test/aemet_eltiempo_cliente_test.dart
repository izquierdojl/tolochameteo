import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tolochameteo/core/api/aemet_eltiempo_cliente.dart';
import 'package:tolochameteo/core/api/aemet_error.dart';

void main() {
  test(
    'consulta la ruta del resumen diario y decodifica ISO-8859-15',
    () async {
      final cliente = AemetEltiempoCliente(
        clienteHttp: MockClient((peticion) async {
          expect(
            peticion.url.toString(),
            'https://www.aemet.es/es/api-eltiempo/udat/tablas-graficas/'
            'diario/9/9569A',
          );
          return http.Response.bytes(
            latin1.encode('<root><estacion nombre="Peña" /></root>'),
            200,
            headers: {'content-type': 'application/xml; charset=ISO-8859-15'},
          );
        }),
      );

      final texto = await cliente.resumenDiarioEstacion('9569A');

      expect(texto, contains('Peña'));
    },
  );

  test('acepta una base relativa para la web', () async {
    final cliente = AemetEltiempoCliente(
      baseUrl: '/aemet-eltiempo',
      clienteHttp: MockClient((peticion) async {
        expect(
          peticion.url.path,
          '/aemet-eltiempo/udat/tablas-graficas/diario/9/9569A',
        );
        return http.Response('<root />', 200);
      }),
    );

    await cliente.resumenDiarioEstacion('9569A');
  });

  test('traduce 404 y los errores de red', () async {
    final noEncontrado = AemetEltiempoCliente(
      clienteHttp: MockClient((_) async => http.Response('', 404)),
    );
    expect(
      () => noEncontrado.resumenDiarioEstacion('0000'),
      throwsA(
        isA<AemetError>().having(
          (error) => error.tipo,
          'tipo',
          TipoErrorAemet.noEncontrado,
        ),
      ),
    );

    final sinRed = AemetEltiempoCliente(
      clienteHttp: MockClient((_) async => throw Exception('sin red')),
    );
    expect(
      () => sinRed.resumenDiarioEstacion('9569A'),
      throwsA(
        isA<AemetError>().having(
          (error) => error.tipo,
          'tipo',
          TipoErrorAemet.red,
        ),
      ),
    );
  });
}
