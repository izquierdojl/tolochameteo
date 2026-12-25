import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../models/version_release.dart';
import 'descarga_actualizacion.dart';

DescargadorActualizacion crearDescargadorActualizacion() =>
    DescargadorActualizacionIo();

class DescargadorActualizacionIo implements DescargadorActualizacion {
  DescargadorActualizacionIo({
    http.Client Function() crearCliente = http.Client.new,
    Future<Directory> Function() temporal = getTemporaryDirectory,
    this.inactividadMaxima = const Duration(seconds: 30),
  }) : _crearCliente = crearCliente,
       _temporal = temporal;

  final http.Client Function() _crearCliente;
  final Future<Directory> Function() _temporal;
  final Duration inactividadMaxima;

  Future<Directory> _carpeta() async =>
      Directory('${(await _temporal()).path}/actualizacion');

  @override
  Future<String> descargar(
    ApkRelease apk, {
    required CancelacionDescarga cancelacion,
    ProgresoDescarga? progreso,
  }) async {
    final cliente = _crearCliente();
    try {
      await limpiar();
      if (cancelacion.cancelada) {
        throw const ErrorDescarga(MotivoDescarga.cancelada);
      }
      final carpeta = await (await _carpeta()).create(recursive: true);
      final archivo = File('${carpeta.path}/$nombreApkRelease');
      final respuesta = await cliente
          .send(
            http.AbortableRequest(
              'GET',
              apk.url,
              abortTrigger: cancelacion.senal,
            ),
          )
          .timeout(inactividadMaxima);
      if (respuesta.statusCode != 200) {
        throw const ErrorDescarga(MotivoDescarga.fallo);
      }
      final huella = await _guardar(
        respuesta.stream.timeout(inactividadMaxima),
        archivo,
        apk.tamanoBytes,
        cancelacion,
        progreso,
      );
      if (huella != apk.sha256) {
        throw const ErrorDescarga(MotivoDescarga.huella);
      }
      return archivo.path;
    } on Exception catch (error) {
      await limpiar();
      if (cancelacion.cancelada) {
        throw const ErrorDescarga(MotivoDescarga.cancelada);
      }
      if (error is ErrorDescarga) rethrow;
      throw const ErrorDescarga(MotivoDescarga.fallo);
    } finally {
      cliente.close();
    }
  }

  Future<String> _guardar(
    Stream<List<int>> datos,
    File archivo,
    int total,
    CancelacionDescarga cancelacion,
    ProgresoDescarga? progreso,
  ) async {
    final captura = _CapturaHuella();
    final calculo = sha256.startChunkedConversion(captura);
    final salida = await archivo.open(mode: FileMode.write);
    var recibidos = 0;
    try {
      await for (final bloque in datos) {
        if (cancelacion.cancelada) {
          throw const ErrorDescarga(MotivoDescarga.cancelada);
        }
        recibidos += bloque.length;
        if (recibidos > total) {
          throw const ErrorDescarga(MotivoDescarga.huella);
        }
        await salida.writeFrom(bloque);
        calculo.add(bloque);
        progreso?.call(recibidos, total);
      }
      if (cancelacion.cancelada) {
        throw const ErrorDescarga(MotivoDescarga.cancelada);
      }
    } finally {
      await salida.close();
      calculo.close();
    }
    return captura.valor.toString();
  }

  @override
  Future<void> limpiar() async {
    try {
      final carpeta = await _carpeta();
      if (await carpeta.exists()) await carpeta.delete(recursive: true);
    } on Exception {
      return;
    }
  }
}

class _CapturaHuella implements Sink<Digest> {
  late Digest valor;

  @override
  void add(Digest data) => valor = data;

  @override
  void close() {}
}
