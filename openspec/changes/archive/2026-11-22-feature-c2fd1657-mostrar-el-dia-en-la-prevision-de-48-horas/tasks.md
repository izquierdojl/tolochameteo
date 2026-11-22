# Tasks

## 1. Formato de días

- [x] 1.1 Añadir `esMismoDia`, `formatearDiaRelativo` y `formatearHoraConDia` en
  `lib/core/utilidades/formato.dart`, con `referencia` opcional; verificar con
  `test/formato_dias_test.dart` los casos de hoy, mañana, otro día y mismo día con horas
  distintas
- [x] 1.2 Reutilizar `esMismoDia` en `formatearHoraDato` y comprobar en el mismo test que
  «Hoy», «Ayer» y la fecha corta siguen mostrándose igual

## 2. Tabla horaria

- [x] 2.1 Mostrar en la cabecera de `TablaHoras` los días que abarca la serie y añadir la
  columna «Día» con la fecha solo en la primera fila de cada jornada; verificar con un
  widget test de 26 horas que cruza medianoche
- [x] 2.2 Destacar con el fondo del tema la fila de las 00:00 y comprobar en el widget test
  que es la primera fila del día nuevo y que las demás no repiten la fecha

## 3. Gráfico

- [x] 3.1 Rotular la medianoche en el eje de `GraficoHoras` con el día corto y usar
  `formatearHoraConDia` en los tooltips; verificar con un widget test que el eje muestra el
  día en el corte y con el test unitario del formateador para el tooltip

## 4. Integración

- [x] 4.1 Ejecutar `npm run verify` y comprobar que formato, análisis y tests quedan en
  verde
- [x] 4.2 Revisar a mano la pestaña «48 horas» con un municipio real y confirmar que se ven
  la cabecera con los días y el corte de medianoche en tabla y gráfico

## Workflow follow-up

- Archivar el change tras la revisión y antes de fusionar en `dev`.
- Verificar con `git status` que código y specs quedan commiteados.
