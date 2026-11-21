# Tasks

## 1. Ventana de consulta

- [x] 1.1 Añadir `retrasoPublicacionAemet`, el reloj inyectable y la nueva ventana de
  consulta en `ObservacionRepositorio`; verificar con
  `test/observacion_repositorio_test.dart` que la petición cubre doce días y devuelve los
  siete más recientes con una fecha fija
- [x] 1.2 Cubrir en el test el caso con menos de siete días disponibles y comprobar que se
  devuelven ordenados y sin rellenar huecos

## 2. Formato del periodo

- [x] 2.1 Añadir `formatearRangoDias` en `lib/core/utilidades/formato.dart` y verificar con
  tests unitarios el mismo mes, el cruce de mes, el cruce de año y un solo día

## 3. UI de climatología

- [x] 3.1 Extraer la tabla a
  `lib/features/estaciones/ui/widgets/tabla_climatologia.dart`, mostrar el periodo cubierto
  y el aviso contextual de retraso, y sustituir el uso en `estaciones_pantalla.dart`;
  verificar con widget tests con datos retrasados y con datos al día
- [x] 3.2 Comprobar que el aviso usa solo colores del tema y que sin climatología la tabla
  no se renderiza pero la observación sigue visible; verificar con un widget test del caso
  vacío y `flutter analyze`
- [x] 3.3 Documentar en el README que AEMET publica la climatología validada con unos
  cuatro días de retraso, con el mismo texto que explica la UI

## 4. Integración

- [x] 4.1 Ejecutar `npm run verify` y comprobar que formato, análisis y tests quedan en
  verde
- [x] 4.2 Revisar a mano la estación de Calanda y confirmar que el periodo mostrado
  coincide con los datos disponibles y que el aviso explica el retraso

## Workflow follow-up

- Archivar el change tras la revisión y antes de fusionar en `dev`.
- Verificar con `git status` que código y specs quedan commiteados.
