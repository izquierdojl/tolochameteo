# Tasks

## 1. Dependencias y configuración de plataforma

- [x] 1.1 Añadir `flutter_local_notifications` y `workmanager` a `pubspec.yaml`; verificar que `flutter pub get`, `flutter analyze` y `flutter test` siguen en verde.
- [x] 1.2 Configurar Android: permiso `POST_NOTIFICATIONS`, icono monocromo, canal `avisos_aemet` y lo necesario para WorkManager; verificar con `flutter build apk --debug`.
- [ ] 1.3 Configurar iOS: permisos de notificación, `UIBackgroundModes` y registro de la tarea periódica en `Info.plist`/`AppDelegate`; verificar con `flutter build ios --no-codesign`.
- [ ] 1.4 Verificar que Linux, Windows y web siguen compilando con las nuevas dependencias; si una plataforma no soporta la notificación, dejarla en modo “solo aviso en la app” y documentarlo.

## 2. Preferencias y estado de notificaciones

- [x] 2.1 Crear `PreferenciasAvisos` y su repositorio en `shared_preferences` con valores por defecto (notificaciones off, amarillo, 15 km, cercanos off, segundo plano off); verificar con tests de lectura, escritura y valores ausentes.
- [x] 2.2 Crear el estado local de avisos notificados por zona, fenómeno y periodo, con línea base y limpieza de caducados; verificar con tests de primera sincronización, repetición y nuevo periodo.

## 3. Servicio de notificaciones

- [x] 3.1 Definir la interfaz `NotificacionesAvisos` (permiso, mostrar, cancelar, agrupar) y una implementación nula/fake para tests; verificar que los widgets y controladores no importan el plugin directamente.
- [x] 3.2 Implementar la implementación con `flutter_local_notifications` para Android, iOS, Linux, Windows y web, con canal, icono, título, cuerpo y payload; verificar con un test de construcción de contenido y una prueba manual en Android.
- [x] 3.3 Implementar el flujo de permisos por plataforma (Android 13+, iOS, web con gesto) y el estado concedido/denegado/bloqueado; verificar con tests del controlador y una prueba manual de denegación.

## 4. Deduplicación y comprobador

- [x] 4.1 Crear `ComprobadorNotificacionesAvisos` con las reglas de aviso nuevo, subida de nivel, bajada, prórroga, primera sincronización y varios favoritos; verificar con tests unitarios de cada regla.
- [x] 4.2 Integrar el comprobador con el repositorio de avisos y las preferencias, sin duplicar lógica entre primer y segundo plano; verificar con un test de dos comprobaciones seguidas y con un cambio de nivel.

## 5. Primer plano y navegación

- [x] 5.1 Cablear la comprobación al cargar, al refrescar y al volver a primer plano con `AppLifecycleState.resumed`; verificar con tests de controlador y una prueba manual de apertura y vuelta.
- [x] 5.2 Implementar la apertura de la sección Avisos y del detalle al pulsar una notificación, incluido el arranque en frío con `getNotificationAppLaunchDetails`; verificar con un test de payload y una prueba manual desde notificación.
- [ ] 5.3 Manejar el caso de aviso caducado al pulsar la notificación; verificar que se muestra el mensaje de aviso finalizado y no una pantalla rota.

## 6. Ajustes de avisos

- [x] 6.1 Añadir la pantalla o tarjeta de ajustes con activar/desactivar, nivel mínimo, radio, avisos cercanos y segundo plano; verificar con widget tests de cada control.
- [x] 6.2 Mostrar el estado del permiso y las limitaciones por plataforma; verificar con widget tests de permiso concedido, denegado y bloqueado.
- [x] 6.3 Persistir los cambios y aplicarlos a la siguiente comprobación; verificar con un test de cambio de nivel/radio y reinicio simulado.

## 7. Segundo plano Android

- [ ] 7.1 Implementar el callback top-level de WorkManager con inicialización de plugins, lectura de favoritos/preferencias y consulta de avisos; verificar con un test del callback y una ejecución manual en emulador.
- [x] 7.2 Registrar la tarea periódica de 30 minutos con restricción de red, cancelarla al desactivar y evitar duplicados; verificar con una prueba manual de activar, desactivar y reiniciar la app.
- [x] 7.3 Documentar el comportamiento de Doze/fabricantes y el hecho de que no hay entrega garantizada; verificar que el texto aparece en Ajustes.

## 8. Segundo plano iOS

- [ ] 8.1 Registrar `BGAppRefreshTask` y el callback de plugins en el AppDelegate; verificar con `flutter build ios --no-codesign` y una prueba en un dispositivo firmado si está disponible.
- [x] 8.2 Documentar que iOS decide cuándo ejecutar, que no funciona con la app terminada y que el release sigue sin firmar; verificar que el texto aparece en Ajustes y en README.
- [ ] 8.3 Si la configuración iOS no se puede validar en este entorno, dejar el segundo plano iOS desactivado por plataforma, mantener el primer plano y anotar la limitación en el change.

## 9. Documentación y cierre

- [x] 9.1 Actualizar `AGENTS.md`, `README.md` y `Acerca de` con dependencias, permisos, privacidad y límites de las notificaciones; verificar con `scripts/check_changes.sh` y `scripts/check_openspec_config.sh`.
- [ ] 9.2 Ejecutar `npm run verify` y los builds de comprobación de Android, web, Linux y Windows; verificar que no hay errores de análisis, tests ni compilación.
- [x] 9.3 Probar en un dispositivo o emulador Android el flujo completo: activar permiso, recibir un aviso nuevo, pulsar la notificación y desactivar; anotar el resultado en el change.

## Workflow follow-up

- Aplicar este change después de archivar `avisos-de-aemet-para-favoritos`.
- Archivar el change cuando la CI esté en verde y las pruebas manuales de plataforma estén anotadas.
- Sincronizar el estado de `todowrite` con este `tasks.md` durante la aplicación.
