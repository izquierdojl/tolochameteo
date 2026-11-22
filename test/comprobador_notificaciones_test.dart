import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tolochameteo/core/models/aviso.dart';
import 'package:tolochameteo/core/models/preferencias_avisos.dart';
import 'package:tolochameteo/features/avisos/data/comprobador_notificaciones.dart';
import 'package:tolochameteo/features/avisos/data/estado_notificaciones_repositorio.dart';
import 'package:tolochameteo/features/avisos/data/preferencias_avisos_repositorio.dart';

import 'avisos_test_helpers.dart';

AvisoAfectado afectado({required NivelAviso nivel, bool dentro = true}) =>
    AvisoAfectado(
      aviso: avisoDemo(nivel: nivel),
      favoritos: [
        FavoritoAfectado(
          favorito: dentro ? favoritoDemo : estacionDemo,
          dentro: dentro,
          distanciaKm: dentro ? 0 : 6,
        ),
      ],
    );

void main() {
  const comprobador = ComprobadorNotificacionesAvisos();

  test('la primera sincronización solo crea la línea base', () {
    final resultado = comprobador.evaluar(
      avisos: [afectado(nivel: NivelAviso.rojo)],
      preferencias: PreferenciasAvisos.porDefecto(),
      estado: EstadoNotificaciones.vacio(),
    );

    expect(resultado.notificar, isEmpty);
    expect(resultado.estado.baselineHecho, isTrue);
    expect(resultado.estado.niveles, hasLength(1));
  });

  test('un aviso nuevo notifica', () {
    final resultado = comprobador.evaluar(
      avisos: [afectado(nivel: NivelAviso.naranja)],
      preferencias: PreferenciasAvisos.porDefecto(),
      estado: const EstadoNotificaciones(baselineHecho: true, niveles: {}),
    );

    expect(resultado.notificar, hasLength(1));
  });

  test('el mismo aviso no se repite', () {
    final aviso = afectado(nivel: NivelAviso.naranja);
    final resultado = comprobador.evaluar(
      avisos: [aviso],
      preferencias: PreferenciasAvisos.porDefecto(),
      estado: EstadoNotificaciones(
        baselineHecho: true,
        niveles: {aviso.aviso.clave: NivelAviso.naranja},
      ),
    );

    expect(resultado.notificar, isEmpty);
  });

  test('una subida de nivel notifica', () {
    final aviso = afectado(nivel: NivelAviso.rojo);
    final resultado = comprobador.evaluar(
      avisos: [aviso],
      preferencias: PreferenciasAvisos.porDefecto(),
      estado: EstadoNotificaciones(
        baselineHecho: true,
        niveles: {aviso.aviso.clave: NivelAviso.amarillo},
      ),
    );

    expect(resultado.notificar, hasLength(1));
  });

  test('una bajada de nivel no notifica y actualiza el estado', () {
    final aviso = afectado(nivel: NivelAviso.amarillo);
    final resultado = comprobador.evaluar(
      avisos: [aviso],
      preferencias: PreferenciasAvisos.porDefecto(),
      estado: EstadoNotificaciones(
        baselineHecho: true,
        niveles: {aviso.aviso.clave: NivelAviso.naranja},
      ),
    );

    expect(resultado.notificar, isEmpty);
    expect(resultado.estado.niveles[aviso.aviso.clave], NivelAviso.amarillo);
  });

  test('respeta el nivel mínimo', () {
    final resultado = comprobador.evaluar(
      avisos: [afectado(nivel: NivelAviso.amarillo)],
      preferencias: PreferenciasAvisos.porDefecto().copyWith(
        nivelMinimo: NivelAviso.naranja,
      ),
      estado: const EstadoNotificaciones(baselineHecho: true, niveles: {}),
    );

    expect(resultado.notificar, isEmpty);
    expect(resultado.estado.niveles, isEmpty);
  });

  test('los avisos cerca solo notifican si se activa', () {
    final aviso = afectado(nivel: NivelAviso.rojo, dentro: false);
    final sinCercanos = comprobador.evaluar(
      avisos: [aviso],
      preferencias: PreferenciasAvisos.porDefecto(),
      estado: const EstadoNotificaciones(baselineHecho: true, niveles: {}),
    );
    final conCercanos = comprobador.evaluar(
      avisos: [aviso],
      preferencias: PreferenciasAvisos.porDefecto().copyWith(
        notificarCercanos: true,
      ),
      estado: const EstadoNotificaciones(baselineHecho: true, niveles: {}),
    );

    expect(sinCercanos.notificar, isEmpty);
    expect(conCercanos.notificar, hasLength(1));
  });

  test('varios favoritos del mismo aviso generan una notificación', () {
    final aviso = avisoAfectadoDemo(nivel: NivelAviso.rojo);
    final resultado = comprobador.evaluar(
      avisos: [aviso],
      preferencias: PreferenciasAvisos.porDefecto(),
      estado: const EstadoNotificaciones(baselineHecho: true, niveles: {}),
    );

    expect(resultado.notificar, hasLength(1));
  });

  test('el estado se guarda y se recupera', () async {
    SharedPreferences.setMockInitialValues({});
    final repositorio = EstadoNotificacionesRepositorio();
    const estado = EstadoNotificaciones(
      baselineHecho: true,
      niveles: {'zona|fenomeno|inicio': NivelAviso.rojo},
    );

    await repositorio.guardar(estado);
    final leido = await repositorio.leer();

    expect(leido.baselineHecho, isTrue);
    expect(leido.niveles['zona|fenomeno|inicio'], NivelAviso.rojo);
  });

  test('un estado corrupto no rompe el arranque', () async {
    SharedPreferences.setMockInitialValues({
      'flutter.avisos_notificados_v1': 'no-json',
    });

    final estado = await EstadoNotificacionesRepositorio().leer();

    expect(estado.baselineHecho, isFalse);
    expect(estado.niveles, isEmpty);
  });

  test('las preferencias se leen y se guardan', () async {
    SharedPreferences.setMockInitialValues({});
    final repositorio = PreferenciasAvisosRepositorio();

    final inicial = await repositorio.leer();
    expect(inicial.notificacionesActivas, isFalse);
    expect(inicial.nivelMinimo, NivelAviso.amarillo);
    expect(inicial.radioKm, 15);
    expect(inicial.notificarCercanos, isFalse);
    expect(inicial.segundoPlano, isFalse);

    await repositorio.guardar(
      inicial.copyWith(
        notificacionesActivas: true,
        nivelMinimo: NivelAviso.naranja,
        radioKm: 30,
        notificarCercanos: true,
        segundoPlano: true,
      ),
    );
    final guardadas = await repositorio.leer();

    expect(guardadas.notificacionesActivas, isTrue);
    expect(guardadas.nivelMinimo, NivelAviso.naranja);
    expect(guardadas.radioKm, 30);
    expect(guardadas.notificarCercanos, isTrue);
    expect(guardadas.segundoPlano, isTrue);
  });
}
