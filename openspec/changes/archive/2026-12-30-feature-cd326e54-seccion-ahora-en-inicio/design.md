# Design

## Context

Motivación en `proposal.md`. Lo que condiciona la solución:

- `PrevisionRepositorio.horaria()` ya resuelve OpenData o XML público, con caché de 10
  minutos. `HoraPrevision` tiene todos los campos necesarios.
- `InicioController` solo pide la previsión diaria, de un máximo de seis municipios, y
  descarta respuestas antiguas con un contador de generación.
- `Favorito` no distingue ninguno como principal. `favoritos_v1` también lo lee la tarea
  de avisos en segundo plano.
- El shell usa `IndexedStack`: Inicio sigue montado al cambiar de sección, así que
  `initState` no sirve para detectar la vuelta.
- Los parsers crean `fechaHora` sin zona horaria, con la hora que publica AEMET. Se asume
  que es la oficial del municipio; la tarea 1.1 lo comprueba con datos reales.

## Goals / Non-Goals

**Goals:**

- Probar la selección de hora y de principal sin red, plugins ni reloj real.
- No cambiar el formato guardado de los favoritos.

**Non-Goals:**

- Una gestión general de zonas horarias.
- Cambiar los parsers o el repositorio de previsión.

## Decisions

### 1. El principal se guarda aparte

`FavoritosRepositorio` guarda el id en la clave `municipio_principal_v1`.
`FavoritosController` expone `municipioPrincipal` (el elegido o el primero) y
`elegirPrincipal(favorito)`. Al quitar el elegido se borra la clave.

*Alternativas:* un campo `principal` en `Favorito` cambiaría el JSON y permitiría varios
marcados; mover el elegido al primer puesto alteraría el orden de las tarjetas.

### 2. Hora oficial con una función pura

Una utilidad en `lib/core/utilidades` recibe un instante y el id del municipio y devuelve
la hora oficial: UTC+1, o UTC+0 en las provincias 35 y 38, más una hora entre el último
domingo de marzo y el de octubre a la 01:00 UTC. Otra función busca en la lista la entrada
con el mismo año, mes, día y hora.

*Alternativas:* `DateTime.now()` local falla con Canarias desde la península y en el
extranjero; usar `timezone` añade una dependencia directa y su base de datos para dos zonas.

*Comprobación (tarea 1.1, 30/12/2026 22:04 UTC):* con el dispositivo a las 23:04 en
península y 22:04 en Canarias, el XML de Madrid (28079) publica horas y orto/ocaso en hora
peninsular (orto 08:37, ocaso 17:57) y el de Santa Cruz de Tenerife (38038) en hora canaria
(orto 07:56, ocaso 18:18, con horas de noche marcadas desde las 19). Se confirma que AEMET
usa la hora oficial local del municipio; la decisión 2 se mantiene.

### 3. La carga vive en `InicioController`

El controlador recibe un reloj inyectable y guarda la previsión horaria junto al id del
municipio, con carga, error y generación propios. La carga de las tarjetas termina y
notifica sin esperar a la de Ahora; `cargar()` inicia ambas por separado y
`actualizarAhora()` solo refresca esta parte. Reutiliza la consulta en curso si siguen
siendo el mismo municipio y la misma configuración; `recargar()` fuerza una consulta
nueva y un cambio de clave o servidor no reutiliza la anterior. La firma de configuración
solo decide esa reutilización: los datos se descartan únicamente al cambiar de municipio
y se conservan si falla una actualización del mismo municipio. Las respuestas antiguas se
descartan por generación y cualquier fallo de Ahora se traduce en un mensaje en español
sin afectar a las tarjetas. La hora se elige al leer el dato, no al recibirlo.

*Alternativa:* reutilizar `PrevisionController` cambiaría el municipio que la persona
tiene abierto en Previsión.

### 4. El shell avisa de la vuelta

El shell llama a `actualizarAhora()` al pasar a Inicio desde otra sección y al reanudar la
app con Inicio visible. La caché evita peticiones repetidas.

*Alternativa:* un temporizador por hora consumiría recursos para un caso poco frecuente;
la hora visible en la sección evita confusiones.

### 5. Presentación

`SeccionAhora` es un widget sin lógica que recibe favorito, hora, carga, error y acción.
Reutiliza `EscenaCielo`, `PildoraDato` y `PildoraViento`, con colores del tema. La
precipitación muestra la probabilidad y, si es mayor que cero, la cantidad en mm.

La chincheta (`push_pin`) va junto a la estrella, rellena en el principal y con tooltip
«Mostrar en Ahora» o «Se muestra en Ahora». Es distinta de la estrella para no confundir
«principal» con «favorito».

## Verificación real de la tarea 4.2

Fecha: 30/12/2026, 23:33 CET, repetida tras el último cambio en `lib/` recompilando el
bundle. Plataforma: Linux x86_64 (KDE Plasma/X11), build release de escritorio
`build/linux/x64/release/bundle/tolochameteo`, zona horaria del proceso `Europe/Madrid`,
sin clave de AEMET y con `AEMET_SERVER_URL` y `PROXY_TOKEN` vacíos en la compilación.
Datos aislados en `/tmp/opencode/tolochameteo-real` con `XDG_DATA_HOME`,
`XDG_CONFIG_HOME`, `XDG_CACHE_HOME` y `HOME` temporales; preferencias iniciales con dos
municipios (Madrid 28079 y Santa Cruz de Tenerife 38038), sin clave y sin configuración
de servidor. Se usó el XML público real de AEMET.

1. **Datos de Ahora:** al abrir la app, la sección muestra «Ahora» con Madrid, 9°,
   «Nubes altas», «Previsión de las 23:00», Sens. 7°, 0 %, O 11 km/h, Racha 21 km/h y
   Hum. 84 %; las dos tarjetas aparecen con Madrid como principal (chincheta rellena) y
   Santa Cruz de Tenerife con chincheta vacía. Captura:
   `/tmp/opencode/tolochameteo-real/r2-run1-inicio.png`.
2. **Cambio de principal:** se pulsó la chincheta de Santa Cruz de Tenerife; la sección
   pasa a mostrar Santa Cruz de Tenerife, 18°, «Poco nuboso», «Previsión de las 22:00»
   (hora local canaria frente a las 23:33 peninsulares), Sens. 18°, 95 %, N 10 km/h,
   Racha 14 km/h y Hum. 90 %, y la preferencia guardada es
   `municipio_principal_v1=38038`. Captura:
   `/tmp/opencode/tolochameteo-real/r2-run1-tras-elegir-principal.png`.
3. **Reinicio del proceso:** se cerró el proceso y se volvió a arrancar con los mismos
   datos aislados; la app arranca con Santa Cruz de Tenerife como principal y la sección
   mantiene sus datos de las 22:00 y la chincheta rellena. Captura:
   `/tmp/opencode/tolochameteo-real/r2-run2-tras-reinicio.png`.
4. **Error sin conexión:** se arrancó el proceso dentro de `unshare -rn` (espacio de red
   aislado del proceso, comprobado con distinto inodo de `/proc/<pid>/ns/net`; no se tocó
   la red del equipo). La sección «Ahora» y ambas tarjetas muestran «No hay conexión o
   AEMET no responde. Comprueba la red y reintenta.», sin cerrar la app ni ocultar las
   tarjetas. Captura: `/tmp/opencode/tolochameteo-real/r2-run3-sin-conexion.png`. Los
   procesos se cerraron al terminar.

## Risks / Trade-offs

- [Confundir la previsión con una medición] → La sección dice «Previsión de las HH:00».
- [Más peticiones a AEMET] → Un solo municipio y caché compartida con Previsión.
- [Elegir principal notifica a todos los oyentes de favoritos] → Inicio y avisos pueden
  refrescarse; las previsiones correctas salen de la caché.
- [Dos iconos reducen el espacio del nombre a 320 dp] → El nombre ya se recorta con
  puntos suspensivos; se cubre con un test.
- [Cambia la regla europea del horario de verano] → Se corrige en una sola función.
- [Limitación conocida en el cambio de marzo] → Afecta cuando la hora oficial del
  municipio cae en el salto de marzo de la zona horaria del dispositivo. Casos comprobados
  con XML sintético del 29/03/2026: (1) dispositivo peninsular y municipio canario, de
  01:00 a 03:00 UTC (02:00–03:59 canarias): etiqueta 03:00 con los datos de las 02;
  (2) dispositivo canario y municipio peninsular, de 00:00 a 01:00 UTC (01:00–01:59
  peninsulares): etiqueta 02:00 con los datos de la 01. En otras zonas con cambio de hora
  puede ocurrir por el mismo mecanismo (deducido, no comprobado). Resolverlo del todo
  exige conservar la hora civil sin normalizar en los parsers, fuera de este diseño.
