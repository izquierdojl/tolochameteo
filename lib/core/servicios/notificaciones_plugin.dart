import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../models/aviso.dart';
import '../utilidades/contenido_notificacion.dart';
import 'notificaciones.dart';

class NotificacionesAvisosPlugin implements NotificacionesAvisos {
  NotificacionesAvisosPlugin({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const _canalId = 'avisos_aemet';
  static const _canalNombre = 'Avisos de AEMET';
  static const _canalDescripcion =
      'Avisos oficiales de AEMET para tus municipios y estaciones favoritos.';

  final FlutterLocalNotificationsPlugin _plugin;
  final ValueNotifier<String?> _pendiente = ValueNotifier(null);
  bool _inicializado = false;
  bool _disponible = true;

  @override
  ValueListenable<String?> get avisoPendiente => _pendiente;

  @override
  Future<void> inicializar() async {
    if (_inicializado) return;
    _inicializado = true;
    try {
      final ajustes = InitializationSettings(
        android: const AndroidInitializationSettings('ic_stat_aviso'),
        iOS: const DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
        macOS: const DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
        linux: const LinuxInitializationSettings(
          defaultActionName: 'Abrir aviso',
        ),
        windows: const WindowsInitializationSettings(
          appName: 'TolochaMeteo',
          appUserModelId: 'com.izquierdojl.tolochameteo',
          guid: '4f3b2c1a-8d7e-4a6b-9c5d-1e2f3a4b5c6d',
        ),
        web: const WebInitializationSettings(),
      );
      await _plugin.initialize(
        settings: ajustes,
        onDidReceiveNotificationResponse: (respuesta) {
          final payload = respuesta.payload;
          if (payload != null && payload.isNotEmpty) {
            _pendiente.value = payload;
          }
        },
      );
      await _crearCanalAndroid();
      final lanzamiento = await _plugin.getNotificationAppLaunchDetails();
      if (lanzamiento?.didNotificationLaunchApp == true) {
        final payload = lanzamiento?.notificationResponse?.payload;
        if (payload != null && payload.isNotEmpty) {
          _pendiente.value = payload;
        }
      }
    } catch (_) {
      _disponible = false;
    }
  }

  Future<void> _crearCanalAndroid() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await android?.createNotificationChannel(
      const AndroidNotificationChannel(
        _canalId,
        _canalNombre,
        description: _canalDescripcion,
        importance: Importance.high,
      ),
    );
  }

  @override
  Future<EstadoPermisoNotificaciones> estadoPermiso() async {
    if (!_disponible) return EstadoPermisoNotificaciones.noSoportado;
    try {
      if (kIsWeb) {
        if (!WebFlutterLocalNotificationsPlugin.isSupported) {
          return EstadoPermisoNotificaciones.noSoportado;
        }
        final web = _plugin
            .resolvePlatformSpecificImplementation<
              WebFlutterLocalNotificationsPlugin
            >();
        final estado = web?.permissionStatus;
        return switch (estado) {
          WebNotificationPermission.granted =>
            EstadoPermisoNotificaciones.concedido,
          WebNotificationPermission.denied =>
            EstadoPermisoNotificaciones.denegado,
          WebNotificationPermission.defaultPermissions =>
            EstadoPermisoNotificaciones.desconocido,
          null => EstadoPermisoNotificaciones.desconocido,
        };
      }
      if (defaultTargetPlatform == TargetPlatform.android) {
        final android = _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        final habilitadas = await android?.areNotificationsEnabled();
        if (habilitadas == null) return EstadoPermisoNotificaciones.desconocido;
        return habilitadas
            ? EstadoPermisoNotificaciones.concedido
            : EstadoPermisoNotificaciones.denegado;
      }
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        final ios = _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >();
        final opciones = await ios?.checkPermissions();
        if (opciones == null) return EstadoPermisoNotificaciones.desconocido;
        return opciones.isEnabled
            ? EstadoPermisoNotificaciones.concedido
            : EstadoPermisoNotificaciones.denegado;
      }
      return EstadoPermisoNotificaciones.concedido;
    } catch (_) {
      return EstadoPermisoNotificaciones.noSoportado;
    }
  }

  @override
  Future<EstadoPermisoNotificaciones> solicitarPermiso() async {
    if (!_disponible) return EstadoPermisoNotificaciones.noSoportado;
    try {
      if (kIsWeb) {
        final web = _plugin
            .resolvePlatformSpecificImplementation<
              WebFlutterLocalNotificationsPlugin
            >();
        await web?.requestNotificationsPermission();
        return await estadoPermiso();
      }
      if (defaultTargetPlatform == TargetPlatform.android) {
        final android = _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        await android?.requestNotificationsPermission();
        return await estadoPermiso();
      }
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        final ios = _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >();
        await ios?.requestPermissions(alert: true, badge: true, sound: true);
        return await estadoPermiso();
      }
      return EstadoPermisoNotificaciones.concedido;
    } catch (_) {
      return EstadoPermisoNotificaciones.noSoportado;
    }
  }

  @override
  Future<void> mostrar(AvisoAfectado aviso) async {
    if (!_disponible) return;
    final contenido = construirContenidoNotificacion(aviso);
    final detalles = NotificationDetails(
      android: const AndroidNotificationDetails(
        _canalId,
        _canalNombre,
        channelDescription: _canalDescripcion,
        importance: Importance.high,
        priority: Priority.high,
        icon: 'ic_stat_aviso',
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
      macOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
      web: const WebNotificationDetails(),
    );
    try {
      await _plugin.show(
        id: _idNotificacion(contenido.clave),
        title: contenido.titulo,
        body: contenido.cuerpo,
        notificationDetails: detalles,
        payload: contenido.clave,
      );
    } catch (_) {
      // Si una plataforma no puede mostrar la notificación, la app sigue
      // funcionando y el aviso permanece en la sección.
    }
  }

  @override
  Future<void> cancelarTodas() async {
    try {
      await _plugin.cancelAll();
    } catch (_) {
      // Sin notificaciones pendientes no hay nada que cancelar.
    }
  }

  @override
  void limpiarAvisoPendiente() => _pendiente.value = null;

  @override
  void dispose() => _pendiente.dispose();

  int _idNotificacion(String clave) {
    var hash = 0x811c9dc5;
    for (final codigo in clave.codeUnits) {
      hash ^= codigo;
      hash = (hash * 0x01000193) & 0x7fffffff;
    }
    return hash;
  }
}
