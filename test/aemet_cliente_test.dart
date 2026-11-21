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

  test('rechaza un texto que no es una clave JWT sin llamar a AEMET', () async {
    final cliente = AemetCliente(
      apiKey: 'TOLOCHAMETEO Aplicación móvil que consulta la previsión',
      clienteHttp: MockClient((_) async {
        fail('No debería llamar a AEMET con una clave con formato inválido');
      }),
    );

    expect(
      () => cliente.probarClave(),
      throwsA(
        isA<AemetError>().having(
          (error) => error.tipo,
          'tipo',
          TipoErrorAemet.claveInvalida,
        ),
      ),
    );
    expect(
      AemetCliente.tieneFormatoDeClave(
        'eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJ4In0.firma',
      ),
      isTrue,
    );
    expect(AemetCliente.tieneFormatoDeClave('texto con espacios'), isFalse);
  });

  test('detecta la página HTML de rechazo de AEMET', () async {
    final cliente = AemetCliente(
      apiKey: 'eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJ4In0.firma',
      clienteHttp: MockClient(
        (_) async => http.Response(
          '<html><head><title>Request Rejected</title></head></html>',
          200,
          headers: {'content-type': 'text/html; charset=utf-8'},
        ),
      ),
    );

    expect(
      () => cliente.probarClave(),
      throwsA(
        isA<AemetError>().having(
          (error) => error.tipo,
          'tipo',
          TipoErrorAemet.rechazo,
        ),
      ),
    );
  });

  test(
    'en modo servidor no envía clave local y usa el token familiar',
    () async {
      var peticiones = 0;
      final cliente = AemetCliente(
        baseUrl: 'https://meteo.test/aemet-api',
        baseUrlDatos: 'https://meteo.test/aemet-sh',
        token: 'token-familiar-de-prueba',
        claveEnServidor: true,
        clienteHttp: MockClient((peticion) async {
          peticiones++;
          expect(
            peticion.headers['x-tolocha-token'],
            'token-familiar-de-prueba',
          );
          expect(peticion.url.queryParameters.containsKey('api_key'), isFalse);
          if (peticiones == 1) {
            expect(
              peticion.url.path,
              '/aemet-api/prediccion/especifica/municipio/diaria/28079',
            );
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

  test('traduce el rechazo de token del servidor', () async {
    final cliente = AemetCliente(
      baseUrl: 'https://meteo.test/aemet-api',
      token: 'token-corto',
      claveEnServidor: true,
      clienteHttp: MockClient(
        (_) async => http.Response(
          jsonEncode({'error': 'token'}),
          401,
          headers: {'x-tolocha-error': 'token'},
        ),
      ),
    );

    expect(
      () => cliente.probarClave(),
      throwsA(
        isA<AemetError>().having(
          (error) => error.tipo,
          'tipo',
          TipoErrorAemet.tokenServidor,
        ),
      ),
    );
  });

  test('sigue el sobre de dos pasos de AEMET', () async {
    final cliente = AemetCliente(
      apiKey: 'eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJ4In0.firma',
      clienteHttp: MockClient((peticion) async {
        if (peticion.url.host == 'opendata.aemet.es') {
          expect(
            peticion.url.queryParameters['api_key'],
            'eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJ4In0.firma',
          );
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
        apiKey: 'eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJ4In0.firma',
        baseUrl: '/aemet-api',
        clienteHttp: MockClient((peticion) async {
          peticiones++;
          if (peticiones == 1) {
            expect(
              peticion.url.path,
              '/aemet-api/prediccion/especifica/municipio/diaria/28079',
            );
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
      apiKey: 'eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJ4In0.firma',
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
