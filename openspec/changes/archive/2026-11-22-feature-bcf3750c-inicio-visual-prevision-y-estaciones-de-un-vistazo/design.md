# Design

## Context

Inicio ya carga la previsión del primer día de cada municipio favorito y la última
observación de cada estación, pero la presenta con un icono pequeño y textos largos.
Los datos llegan de `InicioController`; no hay que cambiar la red ni la persistencia.
Ver `proposal.md` para la motivación.

La observación de AEMET no incluye estado del cielo: solo medidas. La previsión diaria
sí incluye `estadoCielo`, viento y probabilidad. Esa diferencia condiciona el diseño de
las dos tarjetas.

## Goals / Non-Goals

**Goals:**

- Dar prioridad visual a la temperatura, la situación del cielo y el viento.
- Compartir una escena del cielo y una flecha de viento reutilizables por Inicio y, en
  el change siguiente, por Previsión.
- Mantener la tarjeta legible a 320 dp y aprovechar dos columnas en pantallas anchas.
- Conservar los estados de carga, error, sin clave y sin favoritos.
- No introducir assets, dependencias ni peticiones nuevas.

**Non-Goals:**

- Cambiar el modelo de datos de previsión u observación.
- Rediseñar las tarjetas de los siete días o la tabla de 48 horas.
- Añadir un estado del cielo inventado a las estaciones.
- Cambiar el límite actual de seis favoritos por tipo.

## Decisions

### Widgets compartidos en `lib/core/widgets/`

Se crean dos widgets públicos:

- `EscenaCielo`: recibe una situación normalizada y un tamaño; compone sol, nube,
  lluvia, nieve, tormenta, niebla o noche con iconos y colores del tema.
- `FlechaViento`: recibe grados, velocidad y texto de dirección; dibuja una flecha
  girada y el texto `NE 15 km/h`.

**Alternativa descartada:** ilustraciones SVG a medida. Aportan más personalidad, pero
obligan a mantener ocho assets y a coordinarlos con el tema claro/oscuro. La composición
con iconos del tema es suficiente para el vistazo y se puede sustituir después sin
cambiar la API de los widgets.

### Normalización del cielo en `iconos_meteo.dart`

Se añade una clasificación `SituacionCielo` (despejado, poco nuboso, nuboso, cubierto,
lluvia, chubascos, nieve, tormenta, niebla, noche) y una función pura
`situacionDesdeEstado(codigo, descripcion)`. La función corrige el orden actual, que
nunca alcanza `poco nuboso` porque `nuboso` se comprueba antes. Los tests cubren las
descripciones reales de AEMET.

**Alternativa descartada:** condiciones `if` dentro de la tarjeta. Duplicaría la lógica
en Inicio y Previsión y dificultaría los tests.

### Dirección del viento

AEMET publica la dirección como rumbo de donde viene el viento. La flecha se orienta
hacia donde va: `grados + 180` si el icono base apunta al norte. Se añade
`gradosDesdeRumbo(String)` para convertir `N`, `NE`, `SO`, etc. a grados; `C` o vacío se
tratan como calma y no dibujan flecha. El texto de dirección acompaña siempre a la
flecha para que no haya ambigüedad.

**Alternativa descartada:** mostrar solo el texto. Es más simple, pero no resuelve el
objetivo de leer el viento de un vistazo.

### Tarjetas extraídas y testeables

Las tarjetas se extraen de `inicio_pantalla.dart` a
`lib/features/inicio/ui/widgets/tarjeta_municipio_inicio.dart` y
`tarjeta_estacion_inicio.dart`, con clases públicas. Así se pueden probar sin montar
toda la pantalla ni el `ShellPantalla`.

La tarjeta de municipio muestra:

- Nombre, provincia y estrella para quitar el favorito.
- Escena del cielo de 56 px y temperatura máxima/mínima grandes.
- Descripción del cielo con `maxLines` y `TextOverflow.ellipsis`.
- Píldoras de precipitación y viento; si falta el viento, se omite la flecha.
- Barra de progreso o mensaje de error en el mismo espacio.

La tarjeta de estación muestra:

- Nombre, indicativo, provincia y altitud.
- Termómetro grande y temperatura; sensación al lado.
- Humedad, viento con flecha, racha y hora del dato.
- Precipitación o nieve solo si son mayores que cero.
- Sin escena del cielo.

### Rejilla adaptable

`InicioPantalla` usa `LayoutBuilder`: una columna por debajo de 700 dp y dos columnas a
partir de ahí. Para evitar problemas de alturas distintas, se reparten las tarjetas en
dos columnas con `Column`, no con `Wrap` de alturas automáticas.

**Alternativa descartada:** `GridView` con `shrinkWrap`. Dentro del `ListView` de la
pantalla añade complejidad de scroll y no mejora el caso móvil.

### Estados

No se cambia `InicioController`. La tarjeta conserva el `error`, `cargando` y `sinClave`
que ya recibe. El estado vacío y el aviso de clave siguen en la pantalla. Las tarjetas
con datos no se ocultan porque otra falle.

## Risks / Trade-offs

- **La tarjeta de estación puede parecer más pobre sin cielo** → el termómetro grande,
  la humedad, el viento y la hora dan suficiente contexto; si hay lluvia o nieve, se
  añaden sus indicadores.
- **La flecha puede confundir el sentido** → se etiqueta siempre con la dirección
  textual y un `Tooltip`/`Semantics` que dice «Viento del NE».
- **Textos largos a 320 dp** → `maxLines`, `ellipsis` y tests con superficies de 320 dp.
- **Iconos Material distintos según la versión de Flutter** → se usan iconos estables y
  se comprueba el render en el emulador; la escena tiene un fallback de nube.
- **Dos columnas con alturas desiguales** → reparto en dos `Column` en lugar de `Wrap`.

## Migration Plan

- Sin migración de datos ni cambios de API.
- Los favoritos existentes se siguen leyendo con las mismas claves.
- Rollback: revertir el change; no hay estado persistido nuevo.
- Se verifica en Android (principal), Linux y web/Docker con `flutter analyze` y
  `flutter test`; el diseño usa el tema claro y oscuro.
