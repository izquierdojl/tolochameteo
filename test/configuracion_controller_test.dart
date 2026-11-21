import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tolochameteo/core/api/aemet_cliente.dart';
import 'package:tolochameteo/features/configuracion/data/configuracion_repositorio.dart';
import 'package:tolochameteo/features/configuracion/ui/configuracion_controller.dart';

void main() {
  test('carga y prueba el modo servidor central', () async {
    SharedPreferences.setMockInitialValues({
      'flutter.servidor_activo': true,
      'flutter.servidor_url': 'https://meteo.test',
      'flutter.servidor_token': 'token-familiar-1234',
      'flutter.aemet_api_key': '',
    });

    var peticiones = 0;
    final cliente = AemetCliente(
      clienteHttp: MockClient((peticion) async {
        peticiones++;
        expect(peticion.headers['x-tolocha-token'], 'token-familiar-1234');
        if (peticiones == 1) {
          expect(
            peticion.url.path,
            '/aemet-api/prediccion/especifica/municipio/diaria/28079',
          );
          return http.Response(
            jsonEncode({
              'estado': 200,
              'datos': 'https://opendata.aemet.es/opendata/sh/abc',
            }),
            200,
          );
        }
        expect(peticion.url.path, '/aemet-sh/abc');
        return http.Response(
          jsonEncode([
            {'id': '28079', 'nombre': 'Madrid'},
          ]),
          200,
        );
      }),
    );
    final controlador = ConfiguracionController(
      repositorio: ConfiguracionRepositorio(),
      cliente: cliente,
      apiBaseDirecta: 'https://opendata.aemet.es/opendata/api',
    );

    await controlador.cargar();
    expect(controlador.usarServidor, isTrue);
    expect(controlador.servidorUrl, 'https://meteo.test');
    expect(controlador.servidorToken, 'token-familiar-1234');
    expect(controlador.esServidorMismoOrigen, isFalse);
    expect(cliente.claveEnServidor, isTrue);
    expect(cliente.token, 'token-familiar-1234');
    expect(cliente.baseUrl, 'https://meteo.test/aemet-api');
    expect(cliente.baseUrlDatos, 'https://meteo.test/aemet-sh');

    expect(await controlador.probarServidor(), isTrue);
    expect(controlador.servidorCorrecto, isTrue);
    expect(peticiones, 2);
  });

  test('activa el servidor por defecto en compilaciones con URL', () async {
    SharedPreferences.setMockInitialValues({});
    final controlador = ConfiguracionController(
      repositorio: ConfiguracionRepositorio(),
      cliente: AemetCliente(),
      apiBaseDirecta: 'https://opendata.aemet.es/opendata/api',
      servidorPorDefecto: 'https://meteo.jlizquierdo.com/',
      tokenPorDefecto: 'token-familiar-1234',
    );

    await controlador.cargar();
    expect(controlador.usarServidor, isTrue);
    expect(controlador.servidorUrl, 'https://meteo.jlizquierdo.com');
    expect(controlador.servidorToken, 'token-familiar-1234');
  });

  test('exige HTTPS salvo en localhost para probar', () async {
    SharedPreferences.setMockInitialValues({});
    final controlador = ConfiguracionController(
      repositorio: ConfiguracionRepositorio(),
      cliente: AemetCliente(),
      apiBaseDirecta: 'https://opendata.aemet.es/opendata/api',
    );
    await controlador.cargar();

    final httpRemoto = await controlador.guardarServidor(
      activo: true,
      url: 'http://meteo.test',
      token: 'token-familiar-1234',
    );
    expect(httpRemoto, isFalse);
    expect(controlador.mensajeServidor, contains('HTTPS'));

    final httpLocal = await controlador.guardarServidor(
      activo: true,
      url: 'http://127.0.0.1:8082',
      token: 'token-familiar-1234',
    );
    expect(httpLocal, isTrue);
    expect(controlador.servidorUrl, 'http://127.0.0.1:8082');
  });

  test('usa el token de compilación si no hay token guardado', () async {
    SharedPreferences.setMockInitialValues({
      'flutter.servidor_activo': true,
      'flutter.servidor_url': 'https://meteo.jlizquierdo.com',
      'flutter.servidor_token': '',
    });
    final controlador = ConfiguracionController(
      repositorio: ConfiguracionRepositorio(),
      cliente: AemetCliente(),
      apiBaseDirecta: 'https://opendata.aemet.es/opendata/api',
      tokenPorDefecto: 'token-de-compilacion-1234',
    );

    await controlador.cargar();
    expect(controlador.servidorToken, 'token-de-compilacion-1234');
  });

  test('autoactiva el servidor en la web con bases relativas', () async {
    SharedPreferences.setMockInitialValues({});
    final controlador = ConfiguracionController(
      repositorio: ConfiguracionRepositorio(),
      cliente: AemetCliente(),
      apiBaseDirecta: '/aemet-api',
    );

    await controlador.cargar();
    expect(controlador.usarServidor, isTrue);
    expect(controlador.esServidorMismoOrigen, isTrue);
    expect(controlador.servidorRelativoPorDefecto, isTrue);
  });
}
