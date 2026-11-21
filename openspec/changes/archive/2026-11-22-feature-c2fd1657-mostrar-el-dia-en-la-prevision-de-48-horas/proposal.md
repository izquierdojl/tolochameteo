# Proposal

## Why

La pestaña «48 horas» muestra únicamente la hora (`00:00`, `01:00`…) y, al pasar la
medianoche, la serie vuelve a empezar sin indicar a qué día pertenece cada tramo. En una
ventana de dos días el usuario no puede saber si una hora es de hoy o de mañana sin
contar filas.

## What Changes

- Mostrar el día en la cabecera del bloque de previsión horaria (por ejemplo, «Hoy,
  sábado 22» y «Mañana, domingo 23»).
- Marcar visualmente el cambio de día en la tabla de horas cuando la serie pasa por las
  00:00, sin repetir la fecha en cada fila.
- Señalar la medianoche en el eje temporal del gráfico de temperatura y precipitación
  para que el corte de día también sea visible ahí.
- Añadir utilidades de formato para expresar «Hoy», «Mañana» o el día de la semana con
  fecha corta, reutilizables por otras pantallas.
- Cubrir con tests de widget la tabla horaria con datos de dos días consecutivos.

## Capabilities

### New Capabilities

Ninguna.

### Modified Capabilities

- `prevision-municipal`: el requisito de previsión horaria de 48 horas pasa a exigir que
  se identifique el día de cada tramo y el cambio de día a las 00:00, tanto en la tabla
  como en el gráfico.

## Impact

- `lib/features/prevision/ui/widgets/tabla_horas.dart` y
  `lib/features/prevision/ui/widgets/grafico_horas.dart`.
- `lib/core/utilidades/formato.dart` con los nuevos formateadores de día.
- Tests de widget nuevos en `test/`.
- Sin cambios en la API de AEMET, en los modelos ni en las dependencias. La pantalla
  sigue funcionando con datos cacheados y sin conexión.
- Afecta por igual a Android, iOS, Linux, Windows y web/Docker.

## Fuera de alcance

- Cambiar el número de horas mostradas o el rango de la previsión.
- Añadir selector de días o navegación entre jornadas.
- Modificar la previsión diaria de siete días.
- Cambiar el diseño del gráfico más allá de las marcas de medianoche.
