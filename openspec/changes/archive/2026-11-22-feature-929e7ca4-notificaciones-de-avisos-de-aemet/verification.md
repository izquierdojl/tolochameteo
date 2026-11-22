# Verificación

Fecha: 2026-11-22.

## Android (emulador Medium_Phone_API_37.0)

- APK de depuración instalado y app abierta.
- Permiso `POST_NOTIFICATIONS` concedido.
- Avisos activados desde **Ajustes → Notificaciones de avisos**.
- Con la línea base vacía y «Incluir avisos cercanos» activo, se mostró una
  notificación del canal `avisos_aemet`:
  - título: «Aviso amarillo por vientos»;
  - texto: «Gúdar y Maestrazgo · CALANDA y Calanda · hasta Hoy 10:59».
- Al pulsar la notificación se abrió el detalle del aviso en la sección Avisos.
- El trabajo de WorkManager quedó registrado con:
  - red requerida (`NETWORK_TYPE` con Internet);
  - latencia mínima de 30 minutos;
  - servicio `androidx.work.impl.background.systemjob.SystemJobService`.
- Al desactivar las notificaciones se guardaron
  `avisos_notificaciones_activas=false` y `avisos_segundo_plano=false`, y el
  trabajo desapareció de `dumpsys jobscheduler`.

## Compilaciones

- `flutter build apk --debug`: correcto.
- `flutter build web --release --dart-define=AEMET_AVISOS_BASE=/aemet-avisos`:
  correcto.
- `flutter build linux --release`: correcto.
- `npm run verify`: formato, análisis y 194 tests en verde.
- `scripts/check_changes.sh` y `scripts/check_openspec_config.sh`: correctos.

## Cierre por decisión del usuario

El usuario comprobará físicamente iOS, Windows y el callback en segundo plano en sus
dispositivos. Por decisión explícita, las tareas de verificación que no se pueden
ejecutar en este host Linux se cierran y cualquier problema se tratará en una
especificación nueva.

## Limitaciones de este entorno

- La compilación de iOS no está disponible en Linux (`flutter build ios` no
  existe en este host). El `Info.plist` valida como XML, pero la configuración
  de `workmanager_apple`/`BGTaskScheduler` queda pendiente de la CI de macOS.
- La compilación de Windows no está disponible en Linux; queda pendiente de la
  CI de Windows.
- La ejecución forzada del callback de WorkManager con
  `cmd jobscheduler run` no encontró el trabajo por su nombre de namespace; se
  verificó el registro y la cancelación del trabajo, no una ejecución manual
  del callback en el emulador.
- El caso de pulsar una notificación de un aviso ya caducado se cubre en el
  código con un mensaje de aviso finalizado, pero no se ha reproducido con un
  aviso real caducado.
