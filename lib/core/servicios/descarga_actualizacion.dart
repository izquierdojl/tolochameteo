import 'dart:async';

import '../models/version_release.dart';

export 'descarga_actualizacion_web.dart'
    if (dart.library.io) 'descarga_actualizacion_io.dart';

typedef ProgresoDescarga = void Function(int recibidos, int total);

enum MotivoDescarga { cancelada, huella, fallo }

class ErrorDescarga implements Exception {
  const ErrorDescarga(this.motivo);

  final MotivoDescarga motivo;
}

class CancelacionDescarga {
  final Completer<void> _senal = Completer<void>();

  bool get cancelada => _senal.isCompleted;
  Future<void> get senal => _senal.future;

  void cancelar() {
    if (!_senal.isCompleted) _senal.complete();
  }
}

abstract interface class DescargadorActualizacion {
  Future<String> descargar(
    ApkRelease apk, {
    required CancelacionDescarga cancelacion,
    ProgresoDescarga? progreso,
  });

  Future<void> limpiar();
}
