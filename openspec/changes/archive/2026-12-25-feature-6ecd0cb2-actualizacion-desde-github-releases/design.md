# Design

## Context

Motivación en `proposal.md`. Lo que condiciona la solución:

- `izquierdojl/tolochatracks` ya tiene esta función en Android: servicio, instalador,
  controlador, aviso y diálogo. Es la base para portar.
- La API de GitHub devuelve `tag_name`, `html_url` y, por asset, `size` y `digest`
  (`sha256:…`). Comprobado con `v0.9.2`: el APK ocupa 63,6 MB y tiene `digest`.
- Los APK `v0.8.0` y `v0.9.2` tienen el mismo certificado y `versionCode` creciente (13 y
  16), así que Android instala uno sobre otro conservando los datos.
- `minSdk` es 24, y `canRequestPackageInstalls()` y
  `ACTION_MANAGE_UNKNOWN_APP_SOURCES` existen desde API 26.
- El token entra por `String.fromEnvironment('PROXY_TOKEN')`. `release.yml` lo pasa en
  cuatro compilaciones; la imagen web no lo lleva.
- El servidor se activa por defecto aunque no haya token. Entonces `AemetCliente` lo
  prefiere a la clave local, y una instalación nueva haría peticiones condenadas a un 401.

## Goals / Non-Goals

**Goals:**

- Que ningún binario público dé acceso al proxy.
- Que la app sirva a quien no conoce el servidor familiar, sin tocar Ajustes.
- Que la lógica de actualización se pruebe sin red, plugins ni Android.

**Non-Goals:**

- Cambiar el protocolo del proxy.
- Una abstracción genérica de actualizadores por formato de paquete.

## Decisions

### 1. Retirar el token, no ocultarlo

Se quita `PROXY_TOKEN` de `release.yml`. Se mantiene el `--dart-define` para compilaciones
manuales privadas, sin publicarlas.

*Alternativas:* ofuscarlo solo retrasa la extracción; volver a un repo privado rompería la
consulta anónima a GitHub; un token por dispositivo exige gestión de altas; quitar el
token del proxy lo dejaría abierto y gastaría la cuota de AEMET.

### 2. «Servidor activo» y «servidor utilizable» son cosas distintas

`ConfiguracionController` expone `servidorDisponible`: servidor activo y, además, token no
vacío. `_aplicarClientes()`, Inicio y Estaciones usan ese valor; Ajustes sigue mostrando la
preferencia y, si falta el token, deja editar la clave propia. Sin token en nativo se aplica la rama de clave local. En la web del mismo
origen se conserva la petición de token, porque allí no hay acceso directo a OpenData.

La preferencia guardada no se modifica, de modo que al escribir el token el servidor
empieza a usarse sin más pasos.

### 3. Barrera en la CI

`scripts/check_sin_token.sh`, llamado desde `verificar.sh`, falla si `PROXY_TOKEN` aparece
en `.github/workflows/` o en el `Dockerfile` de la web. Es una comprobación estática: no
necesita conocer el token.

### 4. Servicio de actualizaciones con `http`

`ServicioActualizaciones` hace un único `GET` a `releases/latest`, que excluye borradores y
prereleases. Usa `http`, ya presente e inyectable, en vez del `HttpClient` de tolochatracks.
La descarga va por `StreamedResponse`, calcula el SHA-256 sobre el mismo flujo con
`crypto` y escribe en la caché temporal (`path_provider`). Tiene un límite de inactividad
para no quedarse colgada.

El modelo y la comparación de versiones son puros. Se aceptan solo URL HTTPS de
`github.com/izquierdojl/tolochameteo/`; GitHub redirige después a su almacenamiento. Las
implementaciones con `dart:io` quedan tras importación condicional para que la web compile.

### 5. Modo según plataforma

Una función pura devuelve `instalar` (Android), `enlazar` (Linux y Windows) o `ninguno`
(iOS y web). El controlador lo recibe inyectado; la UI no consulta la plataforma.

*Alternativa:* instalar en escritorio obligaría a detectar entre seis formatos y a pedir
privilegios de administrador en algunos.

### 6. Persistencia

`shared_preferences` guarda la preferencia, la fecha de la última respuesta válida, la
versión descartada y los datos mínimos de la última release. Estos últimos, que
tolochatracks no guarda, permiten repetir el aviso dentro de las 24 horas sin otra
consulta. Un dato ausente o corrupto se ignora. Una fecha futura cuenta como caducada.

### 7. Integración en la UI

`main.dart` lanza la comprobación tras `runApp`, sin esperarla. El aviso va en el shell,
encima del contenido y en los dos anchos. La acción manual está en Acerca de y el
interruptor en Ajustes. Colores y estilos salen del tema.

### 8. Instalador nativo compatible con API 24

Canal `com.izquierdojl.tolochameteo/actualizacion` en `MainActivity.kt`:

- `puedeInstalar`: por debajo de API 26 devuelve `true`; desde 26 consulta el sistema.
- `pedirPermiso`: abre los ajustes de la app desde API 26.
- `abrirInstalador`: comparte el APK por `FileProvider` con permiso de lectura temporal.

Se usa una subclase propia de `FileProvider` con autoridad
`${applicationId}.actualizacion`, limitada a la carpeta de actualizaciones de la caché,
para no chocar con proveedores de plugins. El permiso se comprueba antes de descargar.

## Risks / Trade-offs

- [El token publicado ya se considera comprometido] → Rotarlo. Quitar el
  token de las próximas releases no invalida las anteriores.
- [Tras rotarlo, los dispositivos con la app antigua pierden las estaciones] → Pueden
  escribir el token nuevo en Ajustes sin actualizar; la previsión sigue por XML.
- [La versión 0.9.2 y anteriores no saben actualizarse] → La primera instalación con esta
  función será manual.
- [Límite de 60 consultas por hora e IP sin autenticar] → Una consulta automática cada
  24 horas y fallo silencioso.
- [El `digest` procede de la misma cuenta que el APK] → Detecta descargas dañadas, no una
  cuenta comprometida; para eso Android exige la misma firma.
- [Un APK compilado en local lleva la firma de depuración] → Android rechazará la
  actualización sin afectar a la app instalada; se documenta.
- [Android puede pausar la app durante la descarga] → Falla de forma limpia y permite
  reintentar.

## Migration Plan

1. El usuario genera un token nuevo, lo pone en el `.env` del VPS, reinicia el proxy y
   borra el secret `PROXY_TOKEN` de GitHub. Puede hacerse ya: con el secret borrado, ni el
   `release.yml` actual puede incrustar un token.
2. Cada dispositivo familiar guarda el token nuevo en Ajustes, por un canal privado.
3. Se publica la release con este change y se instala a mano por última vez.
4. La siguiente release sirve para comprobar la actualización completa.

Si hay que revertir, se retira la función de actualizaciones; el token no debe volver a
los binarios.
