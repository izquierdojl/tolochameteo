import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tolochameteo/core/models/version_release.dart';
import 'package:tolochameteo/core/servicios/actualizaciones.dart';

import 'actualizaciones_test_helpers.dart';

void main() {
  test('compara versiones como números e ignora el build', () {
    expect(esVersionMayor('0.10.0', '0.9.2'), isTrue);
    expect(esVersionMayor('v1.0.0', '0.99.99'), isTrue);
    expect(esVersionMayor('0.9.2', '0.9.2+16'), isFalse);
    expect(esVersionMayor('0.9.1', '0.9.2'), isFalse);
    expect(esVersionMayor('0.10.0', ''), isFalse);
    expect(esVersionMayor('ultima', '0.9.2'), isFalse);
  });

  group('parser', () {
    test('lee versión, página, tamaño y huella', () {
      final release = VersionRelease.desdeJson(releaseJson('0.10.0'))!;
      expect(release.version, '0.10.0');
      expect(release.pagina.path, endsWith('/releases/tag/v0.10.0'));
      expect(release.apk!.tamanoBytes, 63568858);
      expect(release.apk!.sha256, huellaDemo);
      final copia = VersionRelease.desdeJson(
        jsonDecode(jsonEncode(release.aJson())),
      )!;
      expect(copia.version, release.version);
      expect(copia.apk!.url, release.apk!.url);
    });

    test('sin APK o sin huella válida no hay instalación', () {
      for (final json in [
        releaseJson('0.10.0', conApk: false),
        releaseJson('0.10.0', digest: null),
        releaseJson('0.10.0', digest: 'md5:abc'),
      ]) {
        final release = VersionRelease.desdeJson(json);
        expect(release, isNotNull);
        expect(release!.apk, isNull);
      }
    });

    test('rechaza datos incompletos, ajenos o no estables', () {
      for (final json in <Object?>[
        null,
        [],
        {},
        {'tag_name': 'v0.10.0'},
        releaseJson('0.10.0-beta'),
        {...releaseJson('0.10.0'), 'prerelease': true},
        {...releaseJson('0.10.0'), 'draft': true},
        releaseJson('0.10.0', base: 'https://github.com/otro/tolochameteo'),
        releaseJson('0.10.0', base: 'https://github.com.malo.test/x'),
      ]) {
        expect(VersionRelease.desdeJson(json), isNull, reason: '$json');
      }
    });
  });

  test('elige el modo según la plataforma', () {
    ModoActualizacion modo(TargetPlatform plataforma, {bool web = false}) =>
        modoActualizacion(web: web, plataforma: plataforma);
    expect(modo(TargetPlatform.android), ModoActualizacion.instalar);
    expect(modo(TargetPlatform.linux), ModoActualizacion.enlazar);
    expect(modo(TargetPlatform.windows), ModoActualizacion.enlazar);
    expect(modo(TargetPlatform.iOS), ModoActualizacion.ninguno);
    expect(modo(TargetPlatform.android, web: true), ModoActualizacion.ninguno);
  });

  group('consulta a GitHub', () {
    Future<VersionRelease> consultar(MockClientHandler respuesta) =>
        ServicioActualizacionesGitHub(
          crearCliente: () => MockClient(respuesta),
          tiempoMaximo: const Duration(milliseconds: 50),
        ).ultimaRelease();

    Matcher falla(FalloConsulta fallo) => throwsA(
      isA<ErrorConsultaActualizacion>().having((e) => e.fallo, 'fallo', fallo),
    );

    test('pide la última release sin datos personales', () async {
      late http.Request enviada;
      final release = await consultar((peticion) async {
        enviada = peticion;
        return http.Response(jsonEncode(releaseJson('0.10.0')), 200);
      });
      expect(release.version, '0.10.0');
      expect(
        '${enviada.url}',
        'https://api.github.com/repos/izquierdojl/tolochameteo/releases/latest',
      );
      expect(enviada.headers.keys, ['accept']);
      expect(enviada.body, isEmpty);
    });

    test('distingue los fallos', () async {
      await expectLater(
        consultar((_) async => http.Response('{}', 403)),
        falla(FalloConsulta.limite),
      );
      await expectLater(
        consultar((_) async => http.Response('', 404)),
        falla(FalloConsulta.respuesta),
      );
      await expectLater(
        consultar((_) async => http.Response('<html>', 200)),
        falla(FalloConsulta.respuesta),
      );
      await expectLater(
        consultar((_) async => throw http.ClientException('sin red')),
        falla(FalloConsulta.red),
      );
      await expectLater(
        consultar((_) => Completer<http.Response>().future),
        falla(FalloConsulta.red),
      );
    });
  });
}
