# Design

## Context

La pantalla de estación carga la observación horaria (últimas 24 h) y la climatología
validada de `ObservacionRepositorio`; `_TablaClimatologia` muestra siete días validados y
la nota de retraso. AEMET publica además un resumen diario provisional de los últimos
siete días en el XML público que alimenta su página «Hoy y últimos días»:

```
GET https://www.aemet.es/es/api-eltiempo/udat/tablas-graficas/diario/9/{idema}
```

La respuesta es XML en ISO-8859-15, sin clave, con un `<periodo>` por día
(`tmed`, `tmin`, `tmax`, `pre_0024`, `vmax`, `racha`) y un `<elaborado>` con la hora de
actualización. La web ya tiene la ruta `/aemet-eltiempo` en el proxy y el radar usa esa
misma base; en Android, iOS, Linux y Windows se puede llamar directamente a AEMET.
Ver `proposal.md` y el requisito añadido en `observacion-estaciones`.

## Goals / Non-Goals

**Goals:**

- Cubrir el hueco de los días posteriores al último validado con datos reales de AEMET.
- Verlo **antes** que la climatología validada, sin duplicar fechas ni mezclar calidades.
- Que un fallo de esta fuente no afecte al resto de la pantalla.

**Non-Goals:**

- Sustituir o reinterpretar la climatología validada.
- Agregar la observación horaria para fabricar resúmenes diarios.
- Añadir claves, cuentas o fuentes de terceros.
- Cambiar el número de días validados.

## Decisions

1. **Cliente aislado para la fuente provisional.**
   - `AemetEltiempoCliente` con `baseUrl` por defecto
     `https://www.aemet.es/es/api-eltiempo` y método `resumenDiarioEstacion(idema)`.
   - Para la web se construye con la base relativa `/aemet-eltiempo` (igual que el
     radar), de modo que la petición pasa por el proxy existente; en nativo va directa.
   - Timeout de 20 s, `decodificarBytes` para ISO-8859-15/UTF-8 y traducción de errores a
     `AemetError`. La ruta es pública y no envía la clave ni datos del usuario.
   - Alternativa descartada: reutilizar `AemetXmlCliente`; mezclaría el XML de previsión
     con un endpoint web no documentado y dificultaría sustituirlo si cambia.

2. **Modelo y parser tolerantes.**
   - `ResumenDiarioDia` con `fecha`, `temperaturaMedia`, `temperaturaMin`,
     `temperaturaMax`, `precipitacion`, `vientoMaximo` y `rachaMax`; horas de mínima,
     máxima y racha opcionales.
   - `ResumenDiarioEstacion` con `elaborado` y la lista de días.
   - El parser lee `periodo@local` como fecha, `pre_0024` como precipitación diaria
     (si falta, suma los cuatro tramos de 6 h cuando estén todos) y convierte `vmax` y
     `racha` de km/h a m/s para guardar unidades del SI.
   - Acepta valores vacíos o no numéricos como nulos; un XML sin estación o sin ningún
     día válido lanza `AemetError.formato`.
   - Alternativa descartada: mostrar el viento en km/h; el resto de la app guarda m/s y
     la tabla validada ya usa m/s.

3. **Carga en paralelo y error separado.**
   - `ObservacionRepositorio.resumenReciente(idema)` con caché de 10 minutos, separado de
     la caché de climatología.
   - `ObservacionController` carga primero la observación (para «Ahora») y después la
     climatología y el resumen provisional en paralelo, cada uno con su propio
     `try/catch`. El fallo del resumen no toca `error` ni oculta las otras tablas.
   - `diasRecientes` filtra los días provisionales posteriores al último validado; si no
     hay climatología validada, devuelve todos los provisionales. La función de filtrado
     es pura y se testea aparte.

4. **Bloque separado y delante de la tabla validada.**
   - `TablaResumenReciente` muestra «Días recientes» con un chip «Provisional», el
     periodo, la actualización y una nota: «Datos de AEMET con control de calidad en
     tiempo real; pueden variar respecto a la climatología validada.»
   - Columnas: Día, Media, Mín., Máx., Prec., Viento máx. y Racha. Los valores ausentes
     se muestran como «—»; el viento, en m/s.
   - `SeccionClimatologia` compone `TablaResumenReciente` **arriba** y
     `TablaClimatologia` debajo. Si no hay días recientes, solo se pinta la tabla
     validada; si no hay validados, solo el bloque provisional.
   - Se usa `surfaceContainerHigh`, `secondaryContainer` y tipografía del tema; ningún
     color literal.
   - Alternativa descartada: una única tabla con columna «Estado»; mezcla variables que
     solo existen en una de las fuentes (humedad, presión, viento medio) y hace menos
     evidente qué datos están validados.

5. **Documentación y gobernanza.**
   - README: explicar el resumen provisional y que no sustituye a la climatología
     validada.
   - AGENTS.md §4: añadir la fuente, la ausencia de clave, el etiquetado provisional y la
     ruta `/aemet-eltiempo`; mantener el marcador y las reglas de
     `openspec/config.yaml`.
   - `deploy/VPS.md` ya documenta la ruta del proxy; no cambia.

6. **Tests.**
   - Fixture `test/fixtures/resumen_diario_9569A.xml` con la respuesta real de Calanda.
   - Parser: siete días, fechas, valores, conversión km/h → m/s, campos vacíos y XML
     inválido.
   - Cliente: ruta, decodificación ISO-8859-15, 404 y error de red con `MockClient`.
   - Filtrado: días posteriores al último validado, sin validados y sin días nuevos.
   - Widget: `TablaResumenReciente` con datos y vacío; `SeccionClimatologia` comprueba
     que el bloque provisional aparece antes que la tabla validada.

## Risks / Trade-offs

- **Endpoint web no documentado** → se aísla en un cliente y un parser propios; si
  cambia, el bloque desaparece y la climatología validada sigue funcionando.
- **Datos provisionales con errores** → se etiquetan como tales, no se mezclan con los
  validados y se muestra la advertencia de AEMET.
- **Unidades distintas (km/h frente a m/s)** → conversión en el parser y tests con los
  valores reales del fixture.
- **AEMET aún no ha cerrado el día anterior** → el bloque solo muestra los días que
  devuelve la fuente; no se inventan ni se completan huecos.
- **CORS en web** → se usa la ruta `/aemet-eltiempo` del proxy, ya existente y sin token,
  con la misma configuración que el radar.
- **Dependencia del change de aclaración del retraso** → el bloque se apoya en el periodo
  y el aviso ya planificados; aplicar este change después.

## Migration Plan

Sin migración de datos ni cambios de esquema. La caché nueva dura 10 minutos y se
invalida con «Recargar». Si se revierte, la pantalla vuelve a mostrar solo la
climatología validada sin dejar datos huérfanos.
