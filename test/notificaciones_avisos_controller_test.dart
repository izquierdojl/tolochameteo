import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tolochameteo/core/models/aviso.dart';
import 'package:tolochameteo/core/servicios/notificaciones.dart';
import 'package:tolochameteo/features/avisos/data/preferencias_avisos_repositorio.dart';
import 'package:tolochameteo/features/avisos/ui/notificaciones_avisos_controller.dart';

import 'notificaciones_test_helpers.dart';

void main() {
  late NotificacionesFake notificaciones;
  late SegundoPlanoFake segundoPlano;
  late NotificacionesAvisosController controlador;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    notificaciones = NotificacionesFake();
    segundoPlano = SegundoPlanoFake();
    controlador = NotificacionesAvisosController(
      preferencias: PreferenciasAvisosRepositorio(),
      notificaciones: notificaciones,
      segundoPlano: segundoPlano,
    );
    await controlador.cargar();
  });

  tearDown(() {
    controlador.dispose();
  });

  test('carga los valores por defecto', () {
    expect(controlador.notificacionesActivas, isFalse);
    expect(controlador.nivelMinimo, NivelAviso.amarillo);
    expect(controlador.notificarCercanos, isFalse);
    expect(controlador.segundoPlano, isFalse);
    expect(controlador.permiso, EstadoPermisoNotificaciones.concedido);
  });

  test('activa las notificaciones si se concede el permiso', () async {
    final correcto = await controlador.activarNotificaciones(true);

    expect(correcto, isTrue);
    expect(controlador.notificacionesActivas, isTrue);
    final guardadas = await PreferenciasAvisosRepositorio().leer();
    expect(guardadas.notificacionesActivas, isTrue);
  });

  test('no activa si el permiso se deniega', () async {
    notificaciones.permisoAlSolicitar = EstadoPermisoNotificaciones.denegado;

    final correcto = await controlador.activarNotificaciones(true);

    expect(correcto, isFalse);
    expect(controlador.notificacionesActivas, isFalse);
    expect(controlador.permiso, EstadoPermisoNotificaciones.denegado);
  });

  test('cambia el nivel mínimo y los avisos cercanos', () async {
    await controlador.cambiarNivelMinimo(NivelAviso.rojo);
    await controlador.cambiarNotificarCercanos(true);

    expect(controlador.nivelMinimo, NivelAviso.rojo);
    expect(controlador.notificarCercanos, isTrue);
    final guardadas = await PreferenciasAvisosRepositorio().leer();
    expect(guardadas.nivelMinimo, NivelAviso.rojo);
    expect(guardadas.notificarCercanos, isTrue);
  });

  test('activa y desactiva el segundo plano', () async {
    await controlador.activarNotificaciones(true);

    expect(await controlador.cambiarSegundoPlano(true), isTrue);
    expect(controlador.segundoPlano, isTrue);
    expect(segundoPlano.activo, isTrue);

    expect(await controlador.cambiarSegundoPlano(false), isTrue);
    expect(controlador.segundoPlano, isFalse);
    expect(segundoPlano.activo, isFalse);
  });

  test('no activa el segundo plano sin notificaciones', () async {
    expect(await controlador.cambiarSegundoPlano(true), isFalse);
    expect(controlador.segundoPlano, isFalse);
  });

  test('desactivar cancela notificaciones y segundo plano', () async {
    await controlador.activarNotificaciones(true);
    await controlador.cambiarSegundoPlano(true);

    await controlador.activarNotificaciones(false);

    expect(controlador.notificacionesActivas, isFalse);
    expect(controlador.segundoPlano, isFalse);
    expect(notificaciones.canceladas, isTrue);
    expect(segundoPlano.activo, isFalse);
  });

  test('en una plataforma sin segundo plano no se activa', () async {
    final sinSegundoPlano = SegundoPlanoFake(habilitado: false);
    final otro = NotificacionesAvisosController(
      preferencias: PreferenciasAvisosRepositorio(),
      notificaciones: notificaciones,
      segundoPlano: sinSegundoPlano,
    );
    await otro.cargar();
    await otro.activarNotificaciones(true);

    expect(await otro.cambiarSegundoPlano(true), isFalse);
    expect(otro.segundoPlano, isFalse);
    otro.dispose();
  });

  test('actualiza el estado del permiso', () async {
    notificaciones.permiso = EstadoPermisoNotificaciones.denegado;

    await controlador.actualizarPermiso();

    expect(controlador.permiso, EstadoPermisoNotificaciones.denegado);
  });
}
