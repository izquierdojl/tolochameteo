# Tasks

> Aplicar después del change `feature-07f73fa2-aclarar-el-retraso-de-la-climatologia-de-estaciones`,
> que añade el periodo y el aviso de la tabla validada.

## 1. Cliente y parser

- [x] 1.1 Crear `AemetEltiempoCliente` con la ruta
  `/udat/tablas-graficas/diario/9/{idema}`, base directa o relativa, timeout y
  decodificación tolerante; verificar con `MockClient` la ruta, ISO-8859-15, 404 y error
  de red
- [x] 1.2 Crear `ResumenDiarioEstacion`/`ResumenDiarioDia` y el parser XML; guardar como
  fixture la respuesta real de Calanda y verificar siete días, valores, conversión
  km/h → m/s, campos vacíos y XML inválido con tests unitarios

## 2. Repositorio y controlador

- [x] 2.1 Añadir `resumenReciente` a `ObservacionRepositorio` con caché de 10 minutos y
  errores propios; verificar con un test de repositorio que devuelve los días ordenados y
  que un fallo no afecta a la climatología
- [x] 2.2 Cargar el resumen en paralelo con la climatología en `ObservacionController`,
  exponer `diasRecientes` y `elaboradoReciente` y filtrar los días posteriores al último
  validado; verificar con tests del filtrado (con validados, sin validados y sin días
  nuevos) y de que el error del resumen no sustituye al error principal

## 3. UI

- [x] 3.1 Crear `TablaResumenReciente` con el chip «Provisional», periodo, actualización,
  aviso de AEMET y columnas de día, media, mínima, máxima, precipitación, viento máximo y
  racha; verificar con widget tests con datos y vacío que los valores y el aviso aparecen
- [x] 3.2 Crear `SeccionClimatologia` que pinte el bloque provisional **antes** de
  `TablaClimatologia`; verificar con un widget test que el bloque «Días recientes» aparece
  por encima de «Climatología validada» y que sin días recientes solo queda la validada
- [x] 3.3 Sustituir la tabla de climatología de `estaciones_pantalla.dart` por
  `SeccionClimatologia` y comprobar los estados de carga, sin datos y error; verificar con
  `flutter analyze` y una revisión de la pantalla con datos y sin resumen
- [x] 3.4 Documentar la fuente provisional, la ausencia de clave y el etiquetado en README
  y AGENTS.md, y comprobar que `npm run check:openspec` y `npm run check:changes` siguen
  en verde

## 4. Integración

- [x] 4.1 Ejecutar `npm run verify` y comprobar formato, análisis y tests en verde
- [x] 4.2 Probar con Calanda que el bloque 19–20 aparece antes de la tabla validada 12–18,
  con «Provisional», actualización y valores coherentes
- [x] 4.3 Probar la web con la ruta `/aemet-eltiempo` y comprobar que la caída del resumen
  provisional deja la observación y la climatología validadas intactas

## Workflow follow-up

- Archivar el change tras la revisión y antes de fusionar en `dev`.
- Verificar con `git status` que código y specs quedan commiteados.
