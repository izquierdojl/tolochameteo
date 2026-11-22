# Design

## Context

Ver `proposal.md` para la motivación. La app ya tiene favoritos con coordenadas, un
cliente HTTP inyectable, un shell con secciones y un proxy de solo lectura para la web.
AEMET publica los avisos como CAP 1.2 en un feed público y en XML por aviso; el feed
incluye además un `tar.gz` con el estado completo. La web no puede llamar directamente a
`www.aemet.es` porque no envía `Access-Control-Allow-Origin`.

## Goals / Non-Goals

**Goals:**

- Obtener avisos oficiales sin clave y filtrarlos localmente por favoritos.
- Distinguir con claridad un favorito afectado de uno cercano.
- Mostrar la sección, el resumen de Inicio y el detalle sin depender de mapas.
- Mantener la semántica de error: “no se pudo consultar” no es “no hay avisos”.
- Dejar el acceso a avisos reutilizable para las notificaciones del change siguiente.

**Non-Goals:**

- Notificaciones, push o comprobación en segundo plano.
- Historial CAP, avisos de otros países o avisos nacionales sin favoritos.
- Mapas dentro del detalle.
- Cache en disco de avisos que pueda quedar obsoleto sin avisar.

## Decisions

### 1. Feed público CAP, no OpenData

Se usa `CAP_AFAE_ATOM.xml` y los XML CAP enlazados. OpenData exige clave y devuelve un
`tar.gz`; no aporta nada para este caso y rompería el funcionamiento sin clave. El feed
público es la fuente oficial, se actualiza con cada cambio y admite `If-Modified-Since`.

Alternativas descartadas:

- **OpenData `/avisos_cap`**: requiere clave y añade un segundo modo de datos.
- **GeoJSON diario de la web**: tiene polígonos, pero sus nombres de campo son internos y
  menos estables que CAP.
- **`/api-eltiempo/semaforo`**: solo da el nivel máximo nacional, sin zonas ni favoritos.

### 2. Estado completo en un `tar.gz` con fallback por CAP

El feed incluye como primera entrada el `tar.gz` del estado completo. Se descarga una vez,
se extraen solo los XML cuyo nombre coincide con una entrada activa del feed y se parsean.
Si el `tar.gz` falla, no contiene una entrada o llega descomprimido por
`Content-Encoding`, se pide ese CAP por HTTP. Así se evita lanzar decenas de peticiones
en episodios con muchos avisos y se mantiene el coste en dos peticiones normales.

`archive` ya está en el árbol de dependencias como transitiva; se declara como dependencia
directa para poder usarla en la app. Es Dart puro y funciona también en web.

Alternativa descartada: pedir cada CAP por separado. Es más simple, pero en un episodio
con 40-100 avisos multiplica las peticiones y el consumo.

### 3. Matching por polígono y radio, no por provincia

Cada favorito aporta una coordenada. Se hace point-in-polygon (ray casting) sobre los
polígonos CAP y, si queda fuera, se calcula la distancia mínima a los segmentos.

- Dentro -> `Afecta a`.
- Fuera y a <= radio (15 km por defecto) -> `Cerca de`, con distancia.
- Fuera del radio -> no se asocia.

Los municipios usan el centro de su coordenada; las estaciones, su coordenada exacta. Se
documenta la aproximación en el detalle. El radio se guarda en ajustes y se puede poner a
0 para exigir coincidencia exacta.

Alternativa descartada: asociar por provincia o comunidad. Es más simple, pero produce
falsos positivos en provincias grandes y no resuelve los avisos costeros.

### 4. Modelo de aviso independiente de la UI

`Aviso` contiene zona, fenómeno, nivel, vigencia, probabilidad, descripción, instrucción,
enlace y polígonos. `AvisoAfectado` añade la lista de favoritos con `dentro` y
`distanciaKm`. El controlador calcula la agrupación y el orden; los widgets solo pintan.

La deduplicación usa `zona + fenómeno + inicio + fin`; el nivel se actualiza si AEMET
cambia el aviso. Los verdes y los caducados se descartan en el repositorio, no en la UI.

### 5. Cache en memoria y error explícito

`CacheTemporal` guarda el resultado durante 5 minutos para evitar repetir la consulta al
navegar entre secciones. No hay cache en disco: en una app de avisos es preferible un
error claro a mostrar un aviso caducado como si fuera actual. Si se añade en el futuro,
deberá llevar marca de antigüedad y un aviso visible.

### 6. La sección vive en `avisos-meteorologicos`

La nueva capability posee la sección, el resumen de Inicio y el badge. No se modifica la
spec de `inicio` porque el banner es una forma de presentar la capability de avisos, no
un cambio de los resúmenes de previsión y observación.

### 7. Proxy público para la web

Se añade `/aemet-avisos/` -> `https://www.aemet.es/documentos_d/eltiempo/prediccion/avisos/`
en `server/proxy.mjs`, nginx y Apache. No exige token ni inyecta clave: son datos
públicos. La app nativa usa la URL directa; la web usa la ruta relativa del mismo origen.

### 8. Colores de nivel en el tema

Se amplía `ColoresMeteo` con `avisoAmarillo`, `avisoNaranja` y `avisoRojo`, con variantes
clara y oscura. Los widgets no usan colores literales. El nivel siempre se escribe
(“Amarillo”, “Naranja”, “Rojo”), no solo se representa con color.

## Risks / Trade-offs

- **`tar.gz` con o sin gzip real** -> detectar los bytes mágicos y, si algo no cuadra,
  volver a pedir los CAP individuales.
- **CAP con campos o polígonos ausentes** -> parser tolerante; el aviso se muestra sin
  los datos que falten y, si no hay polígono, no se asocia por geometría. Se registra la
  limitación en el detalle.
- **Muchos avisos o un tar grande** -> extraer solo las entradas del feed y parsear solo
  esas; si en un dispositivo lento se nota, mover el parseo a un isolate.
- **Coordenada del centro del municipio** -> un municipio grande puede quedar fuera de
  una zona que afecta a parte de su término. Se etiqueta como aproximación y se ofrece el
  radio de “cerca”.
- **Avisos costeros** -> el polígono marítimo no contiene el municipio; el radio de
  “cerca” evita el falso negativo, pero se muestra como “Cerca de”, no como “Afecta a”.
- **Cambios en el feed o en la ruta de AEMET** -> URL base configurable por
  `--dart-define`; el parser acepta entradas que no reconoce y las ignora sin romper.
- **AEMET limita o bloquea peticiones** -> cache de 5 minutos, `If-Modified-Since`,
  `User-Agent` identificable y límite de concurrencia en el fallback por CAP.
- **Web sin CORS** -> la ruta del proxy es obligatoria; se prueba en Docker y en el VPS.
- **La sección no sustituye a los canales oficiales** -> texto visible en el detalle y en
  Acerca de; la app no promete exhaustividad ni inmediatez.

## Migration Plan

1. Añadir la ruta `/aemet-avisos/` y las variables de compilación web, sin tocar datos
   existentes.
2. Incorporar cliente, parser, modelos, geometría y repositorio con tests.
3. Añadir controlador, sección, badge, banner de Inicio y ajustes de radio.
4. Actualizar `AGENTS.md`, `openspec/config.yaml`, `README.md` y atribuciones.
5. Probar `flutter analyze`, `flutter test`, `flutter build web` y una consulta real al
   feed. No hay migración de favoritos ni de claves.

Rollback: retirar la sección y la ruta del proxy; los favoritos y la clave no cambian. El
radio de avisos es una preferencia nueva que puede ignorarse sin afectar al arranque.

## Open Questions

Ninguna que cambie el alcance. La conveniencia de un mini-mapa en el detalle se decidirá
en un change posterior; el detalle actual funciona sin mapas.
