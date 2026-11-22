# Tasks

## 1. Base, dependencia y proxy

- [x] 1.1 Declarar `archive` como dependencia directa en `pubspec.yaml` y verificar que `flutter pub get` y `flutter analyze` terminan sin errores.
- [x] 1.2 Añadir la ruta pública `/aemet-avisos/` en `server/proxy.mjs`, `deploy/nginx.conf`, `deploy/apache-meteo.conf` y `Dockerfile`, sin token ni clave; verificar con `node --check server/proxy.mjs` y una petición local al feed a través del proxy.
- [x] 1.3 Documentar la ruta y la variable `AEMET_AVISOS_BASE` en `deploy/VPS.md` y en la compilación web; verificar que `docker compose config` y una compilación web con la variable definida no fallan.

## 2. Modelos, cliente y parser

- [x] 2.1 Crear los modelos inmutables de aviso, nivel, zona y favorito afectado con parseo tolerante a campos ausentes; verificar con tests unitarios de nivel, polígonos y campos opcionales.
- [x] 2.2 Implementar `AemetAvisosCliente` para el feed Atom, el `tar.gz` del estado completo y el fallback por CAP, con timeout, `User-Agent`, `If-Modified-Since` y errores de AEMET; verificar con `MockClient` los casos 200, 304, 429, red y gzip.
- [x] 2.3 Implementar el parser del feed Atom y de los XML CAP (español, nivel, fenómeno, zona, horas, probabilidad, descripción, instrucción y polígonos); verificar con fixtures de aviso amarillo, naranja, rojo, campo ausente y varias áreas.
- [x] 2.4 Implementar la geometría de point-in-polygon y distancia mínima al polígono; verificar con tests de punto interior, exterior, borde, radio 0, costa y coordenadas de Canarias.

## 3. Repositorio y controlador

- [x] 3.1 Crear `AvisosRepositorio` para orquestar feed, tar, CAP, cache temporal y coincidencia con favoritos; verificar con un cliente fake que no se duplican avisos y que un aviso caducado se descarta.
- [x] 3.2 Crear `AvisosController` con estados de carga, error, vacío y resultados, escuchando a favoritos y recalculando sin volver a descargar; verificar con tests de carga, error, sin favoritos y cambio de favoritos.
- [x] 3.3 Añadir la preferencia de radio de avisos (15 km por defecto) en `shared_preferences`; verificar con tests de lectura, escritura y valor por defecto.

## 4. Interfaz

- [x] 4.1 Añadir `SeccionApp.avisos`, la entrada de menú con badge y el cableado del shell; verificar con un widget test del badge y de la navegación a la sección.
- [x] 4.2 Construir `AvisosPantalla` con secciones «Ahora» y «Próximas 48 h», tarjetas por nivel y estados de carga, error, sin favoritos y sin avisos; verificar con widget tests de cada estado.
- [x] 4.3 Construir el detalle del aviso con descripción, instrucción, favoritos afectados, distancia, enlace a AEMET y atribución; verificar con un widget test de aviso completo y de aviso sin probabilidad.
- [x] 4.4 Añadir los colores de nivel a `ColoresMeteo` y el resumen de avisos en Inicio; verificar con widget tests de tema claro/oscuro y de Inicio con y sin avisos.
- [x] 4.5 Añadir el control de radio en Ajustes y la explicación de la diferencia entre «afecta» y «cerca»; verificar con un widget test de cambio de radio y persistencia.

## 5. Integración, documentación y cierre

- [x] 5.1 Actualizar `AGENTS.md`, `openspec/config.yaml`, `README.md` y `Acerca de` con la fuente CAP, la atribución, la privacidad y los límites; verificar con `scripts/check_changes.sh` y `scripts/check_openspec_config.sh`.
- [x] 5.2 Ejecutar `npm run verify` con `flutter analyze`, `flutter test` y `dart format` en verde; verificar que no quedan avisos de análisis ni tests fallidos.
- [x] 5.3 Probar una consulta real al feed y al detalle de un aviso con un favorito dentro y otro cerca, y anotar el resultado en el change; verificar que los niveles, horas y distancias coinciden con AEMET.

## Workflow follow-up

- Archivar el change después de la revisión y de que la CI esté en verde.
- Sincronizar el estado de `todowrite` con este `tasks.md` durante la aplicación.
