import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tolochameteo/core/models/version_release.dart';
import 'package:tolochameteo/core/servicios/descarga_actualizacion.dart';
import 'package:tolochameteo/core/servicios/descarga_actualizacion_io.dart';

void main() {
  late HttpServer servidor;
  late Directory temporal;
  final contenido = List<int>.generate(300000, (i) => i % 251);

  setUp(() async {
    servidor = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    temporal = await Directory.systemTemp.createTemp('actualizacion_test');
  });

  tearDown(() async {
    await servidor.close(force: true);
    await temporal.delete(recursive: true);
  });

  ApkRelease apk({String? huella}) => ApkRelease(
    url: Uri.parse('http://127.0.0.1:${servidor.port}/app.apk'),
    tamanoBytes: contenido.length,
    sha256: huella ?? sha256.convert(contenido).toString(),
  );

  DescargadorActualizacionIo crear() => DescargadorActualizacionIo(
    temporal: () async => temporal,
    inactividadMaxima: const Duration(milliseconds: 400),
  );

  Matcher falla(MotivoDescarga motivo) =>
      throwsA(isA<ErrorDescarga>().having((e) => e.motivo, 'motivo', motivo));

  void sinRestos() =>
      expect(temporal.listSync(recursive: true).whereType<File>(), isEmpty);

  void enviarMitadYEsperar() => servidor.listen((peticion) async {
    peticion.response.contentLength = contenido.length;
    peticion.response.add(contenido.sublist(0, 100000));
    await peticion.response.flush();
  });

  test('descarga, informa del progreso y verifica la huella', () async {
    servidor.listen((peticion) {
      if (peticion.uri.path == '/app.apk') {
        peticion.response.redirect(peticion.requestedUri.resolve('/final'));
      } else {
        peticion.response
          ..add(contenido)
          ..close();
      }
    });
    final avances = <int>[];
    final ruta = await crear().descargar(
      apk(),
      cancelacion: CancelacionDescarga(),
      progreso: (recibidos, total) => avances.add(recibidos),
    );
    expect(await File(ruta).readAsBytes(), contenido);
    expect(avances.last, contenido.length);
    await crear().limpiar();
    sinRestos();
  });

  test('borra el archivo si la huella no coincide', () async {
    servidor.listen((peticion) {
      peticion.response
        ..add(contenido)
        ..close();
    });
    await expectLater(
      crear().descargar(
        apk(huella: '0' * 64),
        cancelacion: CancelacionDescarga(),
      ),
      falla(MotivoDescarga.huella),
    );
    sinRestos();
  });

  test('cancela aunque el servidor no envíe más datos', () async {
    enviarMitadYEsperar();
    final cancelacion = CancelacionDescarga();
    await expectLater(
      crear().descargar(
        apk(),
        cancelacion: cancelacion,
        progreso: (_, _) => cancelacion.cancelar(),
      ),
      falla(MotivoDescarga.cancelada),
    );
    sinRestos();
  });

  test('corta por inactividad', () async {
    enviarMitadYEsperar();
    await expectLater(
      crear().descargar(apk(), cancelacion: CancelacionDescarga()),
      falla(MotivoDescarga.fallo),
    );
    sinRestos();
  });

  test('borra el parcial si se corta la conexión', () async {
    servidor.listen((peticion) async {
      final socket = await peticion.response.detachSocket(writeHeaders: false);
      socket.write(
        'HTTP/1.1 200 OK\r\nContent-Length: ${contenido.length}\r\n\r\n',
      );
      socket.add(contenido.sublist(0, 100000));
      await socket.flush();
      socket.destroy();
    });
    await expectLater(
      crear().descargar(apk(), cancelacion: CancelacionDescarga()),
      falla(MotivoDescarga.fallo),
    );
    sinRestos();
  });

  test('trata un 404 como fallo', () async {
    servidor.listen((peticion) {
      peticion.response
        ..statusCode = 404
        ..close();
    });
    await expectLater(
      crear().descargar(apk(), cancelacion: CancelacionDescarga()),
      falla(MotivoDescarga.fallo),
    );
    sinRestos();
  });
}
