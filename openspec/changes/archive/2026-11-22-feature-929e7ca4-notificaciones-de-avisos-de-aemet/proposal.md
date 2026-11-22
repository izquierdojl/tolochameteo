# Proposal

## Why

La sección de avisos resuelve la consulta cuando la persona abre la app, pero un aviso
oficial pierde parte de su valor si solo se descubre al entrar. La app ya calcula qué
avisos de AEMET afectan a los favoritos; el siguiente paso es avisar con una
notificación estándar del sistema cuando aparezca un aviso nuevo o suba de nivel, sin
crear cuentas ni enviar los favoritos a un servidor.

## What Changes

- Añadir notificaciones locales de avisos con `flutter_local_notifications`, sin push ni
  backend.
- Notificar solo avisos que afecten a favoritos, con un nivel mínimo configurable
  (amarillo por defecto) y, opcionalmente, avisos “cerca” del favorito.
- Evitar ruido: no notificar la primera sincronización, no repetir el mismo aviso, no
  notificar bajadas de nivel ni prórrogas y agrupar los avisos por zona y fenómeno.
- Añadir una pantalla de ajustes de avisos: activar notificaciones, nivel mínimo, radio
  de avisos cercanos y comprobación en segundo plano, con el estado del permiso del
  sistema.
- Comprobar avisos al abrir la app, al volver a primer plano y al refrescar; si el
  usuario lo activa, comprobar también en segundo plano con WorkManager en Android
  (30 minutos) y con BGAppRefresh en iOS (best effort).
- Abrir la sección Avisos, en el aviso correspondiente, al pulsar la notificación.
- Mantener el aviso visible en la sección y en Inicio aunque las notificaciones estén
  desactivadas o el permiso esté denegado.
- Añadir pruebas de deduplicación, umbral, ajustes y servicio de notificaciones con un
  fake, además de pruebas de widget de los estados de permiso.

## Capabilities

### New Capabilities

- `notificaciones-avisos`: notificaciones locales de avisos de AEMET para los
  favoritos, con permisos, preferencias, deduplicación, comprobación en primer plano y
  segundo plano best effort según la plataforma.

### Modified Capabilities

_(ninguna: la sección y el filtrado por favoritos pertenecen a `avisos-meteorologicos`;
esta capacidad solo añade la entrega de notificaciones)_

## Impact

- `pubspec.yaml`: `flutter_local_notifications`; `workmanager` si se confirma la
  comprobación en segundo plano.
- Android: permiso `POST_NOTIFICATIONS`, canal de notificaciones, icono monocromo y
  configuración de WorkManager.
- iOS: permisos de notificación, `UIBackgroundModes` y registro de tareas si se
  confirma el segundo plano; la release sigue sin firmar.
- `lib/core/servicios/notificaciones.dart`, `lib/features/avisos/` y
  `lib/features/configuracion/`: servicio, controlador y ajustes.
- `lib/main.dart` y el shell: inicialización y navegación desde la notificación.
- Linux/Windows: notificación local best effort; sin segundo plano fiable.
- Web/Docker: notificación del navegador solo con la página abierta y permiso explícito;
  sin segundo plano ni push.
- `test/`: fake de notificaciones, deduplicación, preferencias y widgets.
- `AGENTS.md` y `README.md`: permisos, dependencias, límites por plataforma y aviso de
  que la app no sustituye a los canales oficiales de emergencia.
- Afecta a Android (principal), iOS, Linux, Windows y web/Docker con comportamientos
  distintos; la app debe explicar cuáles están disponibles en cada plataforma.

## Fuera de alcance

- Push, FCM, APNs, correo, SMS o un backend que vigile avisos por el usuario.
- Garantizar la entrega inmediata o el funcionamiento con la app cerrada en iOS, Linux,
  Windows o web.
- Notificaciones de todos los avisos de España, sin favoritos.
- Historial de notificaciones, sonidos personalizados, reglas por municipio o por
  fenómeno y silencio programado.
- Cambiar el feed CAP, el filtrado por polígonos o la sección de avisos.
- Sustituir a los canales oficiales de emergencia.
