import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tolochameteo/core/api/aemet_cliente.dart';
import 'package:tolochameteo/core/api/aemet_error.dart';

void main() {
  test('sin clave no se llama a AEMET', () async {
    final cliente = AemetCliente(
      clienteHttp: MockClient((_) async {
        fail('No debería hacer ninguna petición sin clave');
      }),
    );

    expect(
      () => cliente.prediccionDiaria('28079'),
      throwsA(
        isA<AemetError>().having(
          (error) => error.tipo,
          'tipo',
          TipoErrorAemet.sinClave,
        ),
      ),
    );
  });

  test('sigue el sobre de dos pasos de AEMET', () async {
    final cliente = AemetCliente(
      apiKey: 'clave-de-prueba',
      clienteHttp: MockClient((peticion) async {
        if (peticion.url.host == 'opendata.aemet.es') {
          expect(peticion.url.queryParameters['api_key'], 'clave-de-prueba');
          return http.Response(
            jsonEncode({
              'descripcion': 'exito',
              'estado': 200,
              'datos': 'https://datos.aemet.test/prevision',
            }),
            200,
          );
        }
        return http.Response(
          jsonEncode([
            {'id': '28079', 'nombre': 'Madrid'},
          ]),
          200,
        );
      }),
    );

    final datos = await cliente.prediccionDiaria('28079');
    expect(datos, hasLength(1));
    expect((datos.first as Map<String, dynamic>)['nombre'], 'Madrid');
  });

  test(
    'en modo proxy usa rutas relativas y reescribe la URL de datos',
    () async {
      var peticiones = 0;
      final cliente = AemetCliente(
        apiKey: 'clave-de-prueba',
        baseUrl: '/aemet-api',
        clienteHttp: MockClient((peticion) async {
          peticiones++;
          if (peticiones == 1) {
            expect(peticion.url.path, '/aemet-api/maestro/municipio/28079');
            return http.Response(
              jsonEncode({
                'descripcion': 'exito',
                'estado': 200,
                'datos': 'https://opendata.aemet.es/opendata/sh/abc123',
              }),
              200,
            );
          }
          expect(peticion.url.path, '/aemet-sh/abc123');
          return http.Response(
            jsonEncode([
              {'id': '28079', 'nombre': 'Madrid'},
            ]),
            200,
          );
        }),
      );

      await cliente.probarClave();
      expect(peticiones, 2);
    },
  );

  test('traduce el estado 401 del sobre', () async {
    final cliente = AemetCliente(
      apiKey: 'clave-invalida',
      clienteHttp: MockClient(
        (_) async => http.Response(
          jsonEncode({'descripcion': 'petición no autorizada', 'estado': 401}),
          200,
        ),
      ),
    );

    expect(
      () => cliente.observacionEstacion('3195'),
      throwsA(
        isA<AemetError>().having(
          (error) => error.tipo,
          'tipo',
          TipoErrorAemet.noAutorizado,
        ),
      ),
    );
  });
}
