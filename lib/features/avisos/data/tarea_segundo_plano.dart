import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:workmanager/workmanager.dart';

import '../../../core/api/aemet_avisos_cliente.dart';
import '../../../core/servicios/notificaciones_plugin.dart';
import '../../favoritos/data/favoritos_repositorio.dart';
import 'avisos_repositorio.dart';
import 'estado_notificaciones_repositorio.dart';
import 'notificador_avisos.dart';
import 'preferencias_avisos_repositorio.dart';

Future<void> inicializarSegundoPlano() async {
  if (kIsWeb ||
      (defaultTargetPlatform != TargetPlatform.android &&
          defaultTargetPlatform != TargetPlatform.iOS)) {
    return;
  }
  try {
    await Workmanager().initialize(callbackDispatcherAvisos);
  } catch (_) {
    // Si el sistema no permite registrar tareas, queda el primer plano.
  }
}

@pragma('vm:entry-point')
void callbackDispatcherAvisos() {
  Workmanager().executeTask((task, inputData) async {
    WidgetsFlutterBinding.ensureInitialized();
    DartPluginRegistrant.ensureInitialized();
    try {
      await ejecutarComprobacionAvisos();
    } catch (_) {
      // La siguiente ejecución periódica volverá a intentarlo.
    }
    return true;
  });
}

Future<void> ejecutarComprobacionAvisos() async {
  final preferencias = await PreferenciasAvisosRepositorio().leer();
  if (!preferencias.notificacionesActivas) return;

  final favoritos = await FavoritosRepositorio().cargar();
  if (favoritos.isEmpty) return;

  final repositorio = AvisosRepositorio(cliente: AemetAvisosCliente());
  final resultado = await repositorio.cargar(
    favoritos: favoritos,
    radioKm: preferencias.radioKm,
  );

  final notificaciones = NotificacionesAvisosPlugin();
  await notificaciones.inicializar();
  final notificador = NotificadorAvisos(
    preferencias: PreferenciasAvisosRepositorio(),
    estado: EstadoNotificacionesRepositorio(),
    notificaciones: notificaciones,
  );
  await notificador.procesar(resultado.avisos);
  notificaciones.dispose();
}
