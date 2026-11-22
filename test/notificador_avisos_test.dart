import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tolochameteo/core/models/aviso.dart';
import 'package:tolochameteo/core/models/preferencias_avisos.dart';
import 'package:tolochameteo/core/servicios/notificaciones.dart';
import 'package:tolochameteo/features/avisos/data/estado_notificaciones_repositorio.dart';
import 'package:tolochameteo/features/avisos/data/notificador_avisos.dart';
import 'package:tolochameteo/features/avisos/data/preferencias_avisos_repositorio.dart';

import 'avisos_test_helpers.dart';
import 'notificaciones_test_helpers.dart';

void main() {
  late PreferenciasAvisosRepositorio preferencias;
  late EstadoNotificacionesRepositorio estado;
  late NotificacionesFake notificaciones;
  late NotificadorAvisos notificador;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    preferencias = PreferenciasAvisosRepositorio();
    estado = EstadoNotificacionesRepositorio();
    notificaciones = NotificacionesFake();
    notificador = NotificadorAvisos(
      preferencias: preferencias,
      estado: estado,
      notificaciones: notificaciones,
    );
  });

  test('no hace nada si las notificaciones están desactivadas', () async {
    await notificador.procesar([avisoAfectadoDemo()]);

    expect(notificaciones.mostradas, isEmpty);
    final guardado = await estado.leer();
    expect(guardado.baselineHecho, isFalse);
  });

  test('la primera sincronización crea la línea base sin notificar', () async {
    await preferencias.guardar(
      PreferenciasAvisos.porDefecto().copyWith(notificacionesActivas: true),
    );

    await notificador.procesar([avisoAfectadoDemo()]);

    expect(notificaciones.mostradas, isEmpty);
    final guardado = await estado.leer();
    expect(guardado.baselineHecho, isTrue);
    expect(guardado.niveles, hasLength(1));
  });

  test('un aviso nuevo después de la línea base notifica', () async {
    await preferencias.guardar(
      PreferenciasAvisos.porDefecto().copyWith(notificacionesActivas: true),
    );
    await estado.guardar(
      const EstadoNotificaciones(baselineHecho: true, niveles: {}),
    );

    await notificador.procesar([avisoAfectadoDemo()]);

    expect(notificaciones.mostradas, hasLength(1));
  });

  test('un permiso denegado impide notificar sin tocar el estado', () async {
    await preferencias.guardar(
      PreferenciasAvisos.porDefecto().copyWith(notificacionesActivas: true),
    );
    notificaciones.permiso = EstadoPermisoNotificaciones.denegado;

    await notificador.procesar([avisoAfectadoDemo()]);

    expect(notificaciones.mostradas, isEmpty);
    final guardado = await estado.leer();
    expect(guardado.baselineHecho, isFalse);
  });

  test('el estado se guarda después de procesar', () async {
    await preferencias.guardar(
      PreferenciasAvisos.porDefecto().copyWith(notificacionesActivas: true),
    );
    await estado.guardar(
      const EstadoNotificaciones(baselineHecho: true, niveles: {}),
    );

    await notificador.procesar([avisoAfectadoDemo(nivel: NivelAviso.rojo)]);

    final guardado = await estado.leer();
    expect(guardado.niveles.values, contains(NivelAviso.rojo));
  });
}
