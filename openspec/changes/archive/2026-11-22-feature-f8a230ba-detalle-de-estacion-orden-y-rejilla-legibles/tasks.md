# Tasks

## 1. Orden de las tablas

- [x] 1.1 Añadir la función pura `masRecientePrimero<T>(List<T>, DateTime Function(T))`
  y verificar con tests de listas desordenadas, vacías y con fechas repetidas.
- [x] 1.2 Aplicar el orden descendente a `_TablaObservaciones` y comprobar con un widget
  test que la primera fila es la observación más reciente y que el gráfico sigue usando
  la serie ascendente.
- [x] 1.3 Aplicar el orden descendente a `TablaResumenReciente` y `TablaClimatologia`,
  calculando el periodo y el día más reciente sobre el conjunto completo; verificar con
  widget tests de la primera/última fila, del rango y del aviso de validación.

## 2. Rejilla de datos actuales

- [x] 2.1 Extraer `RejillaDatosActuales` y `DatoActual` a
  `lib/features/estaciones/ui/widgets/rejilla_datos_actuales.dart`, con 2 columnas por
  debajo de 520 dp, 3 hasta 719 dp y 4 a partir de 720 dp; verificar con widget tests a
  320 dp y 600 dp.
- [x] 2.2 Integrar la rejilla en `_TarjetaAhora` con los ocho datos actuales y ajustar la
  cabecera para nombres largos; verificar con widget tests de todos los datos, valores
  ausentes y ausencia de desbordamientos.

## 3. Verificación

- [x] 3.1 Ejecutar `dart format .`, `flutter analyze` y `flutter test` y comprobar que
  todo queda en verde.
- [x] 3.2 Probar en el emulador Android y en Linux, en tema claro y oscuro, una estación
  con datos: tablas de reciente a antiguo, periodo correcto y rejilla de dos columnas en
  vertical.

## Workflow follow-up

- Archivar el change después de la revisión y del commit en `dev`.
- Crear el change de documentación al archivar este, cuando la UI esté cerrada.
