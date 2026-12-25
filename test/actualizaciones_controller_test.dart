import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tolochameteo/core/servicios/actualizaciones.dart';
import 'package:tolochameteo/core/servicios/descarga_actualizacion.dart';
import 'package:tolochameteo/features/actualizaciones/data/actualizaciones_repositorio.dart';
import 'package:tolochameteo/features/actualizaciones/ui/actualizaciones_controller.dart';

import 'actualizaciones_test_helpers.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('persistencia', () {
    test('usa valores por defecto sin datos o con datos corruptos', () async {
      for (final guardado in <Map<String, Object>>[
        {},
        {
          'actualizaciones_automatica': 'sí',
          'actualizaciones_ultima': 'ayer',
          'actualizaciones_descartada': 3,
          'actualizaciones_release': '{mal',
        },
        {'actualizaciones_ultima': 9000000000000000000},
      ]) {
        SharedPreferences.setMockInitialValues(guardado);
        final estado = await ActualizacionesRepositorio().leer();
        expect(estado.automatica, isTrue);
        expect(estado.ultimaConsulta, isNull);
        expect(estado.versionDescartada, isNull);
        expect(estado.release, isNull);
      }
    });
  });

  group('comprobación automática', () {
    test('avisa de una versión mayor y espera 24 horas', () async {
      final entorno = EntornoActualizaciones();
      entorno.servicio.release = releaseDemo('0.10.0');
      final controlador = await entorno.crear();
      await controlador.comprobarAlAbrir();
      expect(controlador.avisoVisible, isTrue);

      final otroArranque = await entorno.crear();
      expect(otroArranque.avisoVisible, isTrue);
      entorno.ahora = entorno.ahora.add(const Duration(hours: 23));
      await otroArranque.comprobarAlAbrir();
      expect(entorno.servicio.consultas, 1);

      entorno.ahora = entorno.ahora.add(const Duration(hours: 1));
      await otroArranque.comprobarAlAbrir();
      expect(entorno.servicio.consultas, 2);
    });

    test('un fallo es silencioso y se reintenta al volver a abrir', () async {
      final entorno = EntornoActualizaciones();
      final controlador = await entorno.crear();
      await controlador.comprobarAlAbrir();
      expect(controlador.mensajeManual, isNull);
      expect(controlador.avisoVisible, isFalse);
      await (await entorno.crear()).comprobarAlAbrir();
      expect(entorno.servicio.consultas, 2);
    });

    test('una fecha futura no bloquea la comprobación', () async {
      final entorno = EntornoActualizaciones();
      entorno.servicio.release = releaseDemo('0.9.2');
      await (await entorno.crear()).comprobarAlAbrir();
      entorno.ahora = entorno.ahora.subtract(const Duration(days: 30));
      await (await entorno.crear()).comprobarAlAbrir();
      expect(entorno.servicio.consultas, 2);
    });

    test('respeta la preferencia desactivada tras reiniciar', () async {
      final entorno = EntornoActualizaciones();
      await (await entorno.crear()).cambiarAutomatica(false);
      final controlador = await entorno.crear();
      await controlador.comprobarAlAbrir();
      expect(controlador.automatica, isFalse);
      expect(entorno.servicio.consultas, 0);
    });

    test('iOS y web nunca consultan', () async {
      final entorno = EntornoActualizaciones(modo: ModoActualizacion.ninguno);
      entorno.servicio.release = releaseDemo('9.0.0');
      final controlador = await entorno.crear();
      await controlador.comprobarAlAbrir();
      await controlador.comprobarManual();
      expect(entorno.servicio.consultas, 0);
      expect(controlador.disponible, isNull);
    });

    test('tras actualizar olvida el aviso y borra la descarga', () async {
      final entorno = EntornoActualizaciones();
      entorno.servicio.release = releaseDemo('0.10.0');
      await (await entorno.crear()).comprobarAlAbrir();
      expect(entorno.descargador.limpiezas, 1);

      final actualizada = EntornoActualizaciones(instalada: '0.10.0');
      final controlador = await actualizada.crear();
      await controlador.comprobarAlAbrir();
      expect(controlador.avisoVisible, isFalse);
      expect(actualizada.descargador.limpiezas, 1);
    });
  });

  group('descartes', () {
    test('«Ahora no» dura la sesión', () async {
      final entorno = EntornoActualizaciones();
      entorno.servicio.release = releaseDemo('0.10.0');
      final controlador = await entorno.crear();
      await controlador.comprobarAlAbrir();
      controlador.ocultarAviso();
      expect(controlador.avisoVisible, isFalse);
      expect((await entorno.crear()).avisoVisible, isTrue);
    });

    test('«No avisar» afecta solo a esa versión', () async {
      final entorno = EntornoActualizaciones();
      entorno.servicio.release = releaseDemo('0.10.0');
      final controlador = await entorno.crear();
      await controlador.comprobarAlAbrir();
      await controlador.descartarVersion();

      final otroArranque = await entorno.crear();
      expect(otroArranque.avisoVisible, isFalse);
      await otroArranque.comprobarManual();
      expect(otroArranque.disponible, isNotNull);
      entorno.servicio.release = releaseDemo('0.10.1');
      await otroArranque.comprobarManual();
      expect(otroArranque.avisoVisible, isTrue);
    });
  });

  group('comprobación manual', () {
    test('ignora la preferencia y el límite, e informa', () async {
      final entorno = EntornoActualizaciones();
      entorno.servicio.release = releaseDemo('0.9.2');
      final controlador = await entorno.crear();
      await controlador.cambiarAutomatica(false);
      await controlador.comprobarManual();
      await controlador.comprobarManual();
      expect(entorno.servicio.consultas, 2);
      expect(controlador.mensajeManual, 'Ya tienes la última versión.');
      expect(controlador.falloManual, isFalse);
    });

    test('explica el fallo y permite reintentar', () async {
      final entorno = EntornoActualizaciones();
      entorno.servicio.fallo = FalloConsulta.limite;
      final controlador = await entorno.crear();
      await controlador.comprobarManual();
      expect(controlador.falloManual, isTrue);
      expect(controlador.mensajeManual, FalloConsulta.limite.mensaje);
      expect(controlador.comprobandoManual, isFalse);
    });

    test('sin APK: Android espera y escritorio enlaza', () async {
      final android = EntornoActualizaciones();
      android.servicio.release = releaseDemo('0.10.0', conApk: false);
      final enAndroid = await android.crear();
      await enAndroid.comprobarManual();
      expect(enAndroid.disponible, isNull);
      expect(enAndroid.mensajeManual, contains('aún no está disponible'));
      expect(enAndroid.falloManual, isTrue);

      SharedPreferences.setMockInitialValues({});
      final linux = EntornoActualizaciones(modo: ModoActualizacion.enlazar);
      linux.servicio.release = releaseDemo('0.10.0', conApk: false);
      final enLinux = await linux.crear();
      await enLinux.comprobarManual();
      expect(await enLinux.abrirDescarga(), isTrue);
      expect(linux.enlaces.single.path, endsWith('/releases/tag/v0.10.0'));
      await enLinux.actualizar();
      expect(linux.descargador.descargas, 0);
    });
  });

  group('instalación', () {
    late EntornoActualizaciones entorno;
    late ActualizacionesController controlador;

    setUp(() async {
      entorno = EntornoActualizaciones();
      entorno.servicio.release = releaseDemo('0.10.0');
      controlador = await entorno.crear();
      await controlador.comprobarManual();
    });

    test('descarga y abre el instalador con el archivo verificado', () async {
      await controlador.actualizar();
      expect(controlador.fase, FaseDescarga.instalador);
      await controlador.reabrirInstalador();
      expect(entorno.instalador.abiertos, ['/cache/app.apk', '/cache/app.apk']);
      expect(entorno.descargador.descargas, 1);
    });

    test('sin permiso no descarga; al concederlo continúa', () async {
      entorno.instalador.permitido = false;
      await controlador.actualizar();
      expect(controlador.fase, FaseDescarga.permiso);
      expect(entorno.descargador.descargas, 0);
      await controlador.pedirPermiso();
      expect(entorno.instalador.permisosPedidos, 1);
      entorno.instalador.permitido = true;
      await controlador.actualizar();
      expect(controlador.fase, FaseDescarga.instalador);
    });

    test('huella distinta o fallo no abren el instalador', () async {
      for (final motivo in [MotivoDescarga.huella, MotivoDescarga.fallo]) {
        entorno.descargador.alDescargar = (_, _) async =>
            throw ErrorDescarga(motivo);
        await controlador.actualizar();
        expect(controlador.fase, FaseDescarga.error);
        expect(controlador.errorDescarga, isNotEmpty);
      }
      expect(entorno.instalador.abiertos, isEmpty);
    });

    test('se puede cancelar desde el primer momento', () async {
      entorno.descargador.alDescargar = (cancelacion, _) async {
        await cancelacion.senal;
        throw const ErrorDescarga(MotivoDescarga.cancelada);
      };
      final actualizacion = controlador.actualizar();
      controlador.cancelarDescarga();
      await actualizacion;
      expect(controlador.fase, FaseDescarga.inactiva);
      expect(entorno.instalador.abiertos, isEmpty);
    });

    test('avisa si el instalador no se abre', () async {
      entorno.instalador.abre = false;
      await controlador.actualizar();
      expect(controlador.fase, FaseDescarga.error);
      expect(controlador.errorDescarga, contains('instalador'));
    });
  });
}
