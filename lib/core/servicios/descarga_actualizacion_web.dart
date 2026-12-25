import '../models/version_release.dart';
import 'descarga_actualizacion.dart';

DescargadorActualizacion crearDescargadorActualizacion() =>
    const _DescargadorNoDisponible();

class _DescargadorNoDisponible implements DescargadorActualizacion {
  const _DescargadorNoDisponible();

  @override
  Future<String> descargar(
    ApkRelease apk, {
    required CancelacionDescarga cancelacion,
    ProgresoDescarga? progreso,
  }) async => throw const ErrorDescarga(MotivoDescarga.fallo);

  @override
  Future<void> limpiar() async {}
}
