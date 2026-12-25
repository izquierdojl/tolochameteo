# Tasks

Cada tarea termina con `flutter analyze` y `flutter test` en verde.

## 1. Token familiar

- [x] 1.1 Quitar `PROXY_TOKEN` de las cuatro compilaciones de `release.yml`; verificar que `grep -rn PROXY_TOKEN .github Dockerfile` no devuelve nada
- [x] 1.2 Crear `scripts/check_sin_token.sh` y llamarlo desde `verificar.sh`; verificar que pasa y que falla al reintroducir el token en una copia temporal
- [x] 1.3 Añadir `servidorDisponible` y aplicar la clave local en nativo cuando falte el token; verificar con tests: sin token ni clave, con clave propia, token añadido después, token guardado y web del mismo origen
- [x] 1.4 Adaptar Inicio, Estaciones y «Probar servidor» a la falta de token; verificar con tests de widgets los mensajes y que no hay peticiones al proxy
- [x] 1.5 Actualizar `AGENTS.md` (§4 y §11.12), `.env.example`, `docs/servidor-central.md` y `deploy/VPS.md` (repo público, token manual y pasos de rotación); verificar que ningún documento indica que las releases llevan el token

## 2. Consulta de versiones

- [x] 2.1 Añadir `crypto` y `path_provider` como dependencias directas y reflejarlas en `AGENTS.md` §2; verificar con `flutter pub get`
- [x] 2.2 Crear el modelo de release, su parser y la comparación de versiones; verificar con tests de campos ausentes, URL ajena, `0.9.2` frente a `0.10.0`, build ignorado y release sin APK o huella
- [x] 2.3 Implementar la consulta con `http` inyectable; verificar con `MockClient` éxito, tiempo agotado, 403 y JSON inválido, y que no se envían datos personales
- [x] 2.4 Persistir preferencia, última consulta, versión descartada y última release; verificar con tests de valores por defecto, corruptos y fecha futura

## 3. Controlador y pantallas

- [x] 3.1 Crear el modo por plataforma y el controlador con comprobación automática y manual; verificar con tests el límite de 24 horas, los descartes, el aviso persistido y que iOS y web no consultan
- [x] 3.2 Mostrar el aviso en el shell y lanzar la comprobación tras `runApp`; verificar con tests de widgets en ancho móvil y escritorio, claro y oscuro
- [x] 3.3 Añadir la comprobación manual y el texto de privacidad en Acerca de; verificar con tests carga, al día, disponible y error
- [x] 3.4 Añadir el interruptor en Ajustes; verificar con tests que se guarda y que no aparece en iOS ni web
- [x] 3.5 Abrir la release en Linux y Windows, con la dirección visible si falla; verificar con un lanzador falso

## 4. Descarga e instalación en Android

- [x] 4.1 Implementar la descarga con progreso, cancelación, SHA-256 y borrado de parciales; verificar con tests de éxito, corte, cancelación, inactividad y huella distinta
- [x] 4.2 Añadir permiso, `FileProvider` y canal nativo con el tratamiento de API 24 y 25; verificar con `flutter build apk --debug` y revisando el manifiesto combinado
- [x] 4.3 Crear el diálogo de descarga y el flujo de permiso; verificar con tests de widgets progreso, cancelar, permiso pendiente, error e instalador abierto
- [x] 4.4 Actualizar `AGENTS.md` (§4, §5, §11 y §12), el contexto y la regla de fuentes de `openspec/config.yaml`, y `README.md`; verificar con `scripts/check_openspec_config.sh`

## 5. Verificación conjunta

- [x] 5.1 Ejecutar `npm run verify` y compilar web, Linux y APK; verificar que todo termina en verde
- [x] 5.2 Probar en emuladores API 24 y API 26 o posterior la descarga, el permiso y la instalación sobre una versión anterior con la misma firma; verificar que se conservan favoritos y ajustes

## Workflow follow-up

- El usuario rota el token en el VPS, borra el secret `PROXY_TOKEN` de GitHub y reparte el token nuevo.
- Tras la primera release, extraer sus binarios y comprobar que el token antiguo no aparece.
- Con la segunda release, comprobar la actualización completa desde la app publicada.
- Archivar el change cuando se cumplan los requisitos de revisión.
