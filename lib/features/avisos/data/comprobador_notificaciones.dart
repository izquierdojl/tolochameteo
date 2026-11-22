import '../../../core/models/aviso.dart';
import '../../../core/models/preferencias_avisos.dart';
import 'estado_notificaciones_repositorio.dart';

class ResultadoComprobacionNotificaciones {
  const ResultadoComprobacionNotificaciones({
    required this.notificar,
    required this.estado,
  });

  final List<AvisoAfectado> notificar;
  final EstadoNotificaciones estado;
}

class ComprobadorNotificacionesAvisos {
  const ComprobadorNotificacionesAvisos();

  ResultadoComprobacionNotificaciones evaluar({
    required List<AvisoAfectado> avisos,
    required PreferenciasAvisos preferencias,
    required EstadoNotificaciones estado,
  }) {
    final actuales = <String, NivelAviso>{};
    final notificar = <AvisoAfectado>[];

    for (final afectado in avisos) {
      if (!afectado.afecta && !preferencias.notificarCercanos) continue;
      if (afectado.aviso.nivel.prioridad < preferencias.nivelMinimo.prioridad) {
        continue;
      }

      final clave = afectado.aviso.clave;
      actuales[clave] = afectado.aviso.nivel;
      if (!estado.baselineHecho) continue;

      final anterior = estado.niveles[clave];
      if (anterior == null ||
          afectado.aviso.nivel.prioridad > anterior.prioridad) {
        notificar.add(afectado);
      }
    }

    return ResultadoComprobacionNotificaciones(
      notificar: notificar,
      estado: EstadoNotificaciones(baselineHecho: true, niveles: actuales),
    );
  }
}
