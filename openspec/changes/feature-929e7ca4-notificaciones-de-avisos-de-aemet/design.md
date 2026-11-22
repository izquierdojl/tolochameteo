# Design

## Context

Ver `proposal.md` para la motivación y el change `avisos-de-aemet-para-favoritos` para
la sección, el filtrado y el modelo de avisos. Este change consume ese resultado y añade
la entrega por notificación. La app ya usa `shared_preferences` para ajustes y favoritos,
tiene un shell con secciones y un patrón de controladores con `provider`. No hay backend
ni cuentas.

## Goals / Non-Goals

**Goals:**

- Notificar avisos nuevos o escalados que afecten a favoritos, sin ruido ni duplicados.
- Funcionar sin push y sin enviar favoritos.
- Comprobar al abrir, al volver a primer plano y al refrescar.
- Añadir comprobación en segundo plano en Android y iOS cuando el usuario la active.
- Explicar con claridad los límites de cada plataforma.

**Non-Goals:**

- Garantizar entrega inmediata o con la app cerrada en todas las plataformas.
- Push, FCM, APNs, correo, SMS o un servidor que vigile avisos.
- Historial de notificaciones, sonidos personalizados o reglas por fenómeno.
- Cambiar el feed CAP, el matching por polígonos o la sección de avisos.

## Decisions

### 1. `flutter_local_notifications` como capa de entrega

Se usa la librería estándar para notificaciones locales. La app no habla directamente con
el sistema: un servicio inyectable (`NotificacionesAvisos`) encapsula permiso, mostrar,
cancelar y agrupar. En tests se usa un fake; los widgets no conocen la librería.

Alternativas descartadas:

- **Canal nativo propio**: más código por plataforma y más superficie de error.
- **Push**: exige backend, cuentas y enviar los favoritos; rompe la privacidad.
- **Solo avisos dentro de la app**: no cumple la petición de notificación del sistema.

### 2. Un único estado de deduplicación compartido

La clave es `zona + fenómeno + inicio`. El valor guarda nivel, fin y fecha de
notificación. El estado vive en `shared_preferences` y lo usan tanto la comprobación en
primer plano como la de segundo plano.

Reglas:

- Primera sincronización: se marca como línea base y no se notifica cada aviso existente.
- Aviso nuevo: notifica si llega al nivel mínimo.
- Subida de nivel: notifica.
- Bajada, prórroga o mismo nivel: no notifica.
- Varios favoritos en el mismo aviso: una sola notificación.
- Periodos caducados: se eliminan del estado.

La lógica se extrae a un caso de uso (`ComprobadorNotificacionesAvisos`) para no
duplicarla entre el controlador y el isolate de fondo.

### 3. Primer plano con el ciclo de vida de la app

`AvisosController` comprueba al cargar y al refrescar. El shell escucha
`AppLifecycleState.resumed` y, si han pasado más de 10 minutos, vuelve a comprobar. La
notificación se muestra después de actualizar el estado de la sección, para que la app
nunca dependa de la notificación para mostrar el aviso.

### 4. Segundo plano con WorkManager en Android y BGAppRefresh en iOS

- **Android**: tarea periódica de 30 minutos con restricción de red. WorkManager puede
  retrasarla por Doze o por el fabricante; la app lo explica y no promete puntualidad.
- **iOS**: `BGAppRefreshTask` con frecuencia deseada de 30 minutos. El sistema decide si
  se ejecuta; no se ejecuta con la app terminada. Se documenta como best effort.
- **Linux/Windows**: no se ofrece segundo plano fiable; solo notificación local cuando la
  app comprueba.
- **Web**: no hay segundo plano sin push; la notificación del navegador solo se muestra
  con la página abierta y permiso explícito.

El callback de fondo es una función top-level con `@pragma('vm:entry-point')`. Dentro se
inicializan los plugins (`DartPluginRegistrant.ensureInitialized()`), se leen favoritos y
preferencias, se consulta el feed y se usa el mismo comprobador. No se abre UI ni se
depende de `BuildContext`.

### 5. Permisos y estados

- Android 13+: `POST_NOTIFICATIONS`; se pide al activar el interruptor, no al arrancar.
- iOS: alertas, insignia y sonido; se pide al activar.
- Web: permiso solo tras una acción del usuario.
- Si el permiso se deniega, el interruptor vuelve a apagado y se explica cómo abrirlo en
  los ajustes del sistema; no se insiste en cada arranque.
- Si el permiso está bloqueado, la app muestra el estado y mantiene los avisos en la
  sección.

### 6. Contenido y navegación

Título: `Aviso {nivel} por {fenómeno}`. Cuerpo: zona, uno o dos favoritos afectados y
hora de fin. Se usa un canal `avisos_aemet` con importancia alta y un icono monocromo.
El payload lleva la clave del aviso.

Al pulsar:

- Si la app está viva, el shell abre `SeccionApp.avisos` y el detalle.
- Si la app arranca desde la notificación, se lee
  `getNotificationAppLaunchDetails` y se aplica la sección inicial después de `runApp`.
- Si el aviso ya caducó, se muestra un mensaje de aviso finalizado con acceso a la
  sección.

Para evitar acoplar el servicio al shell, el servicio publica una `ValueNotifier` con la
clave pendiente; el shell la consume y la limpia.

### 7. Ajustes persistentes y por plataforma

Se añade `PreferenciasAvisos` a `shared_preferences`:

- `notificacionesActivas` (por defecto `false`).
- `nivelMinimo` (por defecto amarillo).
- `radioKm` (15 por defecto, compartido con la sección).
- `notificarCercanos` (por defecto `false`).
- `segundoPlano` (por defecto `false`).

La pantalla de ajustes muestra u oculta el interruptor de segundo plano según la
plataforma y explica el límite. Desactivar notificaciones cancela la tarea y las
notificaciones pendientes.

### 8. Sin notificaciones falsas ante errores

Si la consulta falla, no se notifica nada y se conserva el estado anterior. La próxima
comprobación vuelve a intentarlo. Un aviso que desaparece del feed se considera
finalizado y se limpia del estado, sin generar una notificación de “fin”.

## Risks / Trade-offs

- **El plugin añade compilación nativa en Linux/Windows/web** -> probar los builds de CI;
  si una plataforma no soporta toast, se degrada a aviso en la app y se documenta.
- **WorkManager en iOS requiere configuración de AppDelegate e Info.plist** -> seguir la
  documentación del plugin, probar en un dispositivo firmado y aceptar que el sistema
  decide; la release iOS sigue sin firmar.
- **WorkManager puede retrasarse por Doze o el fabricante** -> explicarlo en Ajustes y no
  prometer inmediatez.
- **Doble comprobación primer plano/segundo plano** -> estado de deduplicación compartido
  y una marca de última comprobación; si dos ejecuciones coinciden, la segunda no repite
  la notificación.
- **Notificación pulsada con la app fría** -> `getNotificationAppLaunchDetails` y una
  sección inicial; probar el arranque desde notificación.
- **Permiso denegado o bloqueado** -> no insistir; mantener la sección y explicar los
  ajustes del sistema.
- **Web sin segundo plano** -> no ofrecer un interruptor que no funciona; mostrar la
  limitación.
- **Avisos sensibles para la seguridad** -> texto visible de que la app no sustituye a
  los canales oficiales y de que una notificación puede retrasarse.

## Migration Plan

1. Añadir dependencias y configuración de plataforma sin activar nada por defecto.
2. Implementar el servicio, el comprobador y los ajustes con tests y fake.
3. Cablear primer plano y probar apertura, vuelta y refresco.
4. Añadir Android/iOS en segundo plano y probar en dispositivos; si una plataforma falla,
   se deja en primer plano y se documenta.
5. Actualizar `AGENTS.md`, `README.md` y permisos.

Rollback: desactivar notificaciones y segundo plano, cancelar la tarea y retirar el
plugin. Las preferencias nuevas se ignoran y los avisos siguen en la sección.

## Open Questions

Ninguna que cambie el alcance. La conveniencia de notificar también avisos “cerca” por
defecto se decide en producto: el diseño parte de `false` para evitar falsos avisos.
